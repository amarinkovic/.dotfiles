----------------=[ Mouse hover docs ]=-------------------------------------------------------
--
-- IntelliJ-style documentation popup: rest the pointer on a symbol and its LSP
-- hover docs open next to it; move away and they close again. Both directions
-- are debounced, so sweeping the pointer across the buffer opens nothing, and
-- there is time to travel from the symbol into the popup before it closes.
--
-- Clicking inside the popup moves the cursor into it and pins it: it then stays
-- open wherever the pointer goes, so text can be selected and yanked. It closes
-- on q / <Esc>, or when focus goes back to another window.

local M = {}

local SHOW_DELAY = 300 -- ms the pointer must rest on a symbol before docs open
local HIDE_DELAY = 250 -- ms after leaving the symbol/popup before docs close
local METHOD = "textDocument/hover"

---@class MouseHoverTarget
---@field win integer
---@field buf integer
---@field line integer 1-based
---@field col integer 1-based byte column under the pointer
---@field first integer 1-based byte column where the word starts
---@field text string

local show_timer = assert(vim.uv.new_timer())
local hide_timer = assert(vim.uv.new_timer())
local float_win ---@type integer?
local shown ---@type MouseHoverTarget? symbol the open popup documents
local pending ---@type MouseHoverTarget? symbol being debounced / requested
local generation = 0 -- bumped whenever the pending target changes; drops stale replies

function M.is_open()
  return float_win ~= nil and vim.api.nvim_win_is_valid(float_win)
end

--- Pinned: the cursor is inside the popup (the user clicked into it).
local function is_pinned()
  return M.is_open() and vim.api.nvim_get_current_win() == float_win
end

local function close()
  hide_timer:stop()
  if M.is_open() then
    vim.api.nvim_win_close(float_win, true)
  end
  float_win, shown = nil, nil
end

local function cancel_pending()
  show_timer:stop()
  pending = nil
  generation = generation + 1
end

local function same(a, b)
  return a and b and a.win == b.win and a.buf == b.buf and a.line == b.line and a.first == b.first
end

--- The word under the pointer, if it is on one in an LSP-backed buffer.
---@return MouseHoverTarget?
local function target_at(mouse)
  local win = mouse.winid
  if win == 0 or mouse.line == 0 or mouse.column == 0 or not vim.api.nvim_win_is_valid(win) then
    return
  end
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if #vim.lsp.get_clients({ bufnr = buf, method = METHOD }) == 0 then
    return
  end
  -- getmousepos() clamps to the nearest character (past end of line, below the
  -- last line, ...), so check the pointer really is on top of that character.
  local pos = vim.fn.screenpos(win, mouse.line, mouse.column)
  if pos.row ~= mouse.screenrow or mouse.screencol < pos.col or mouse.screencol > pos.endcol then
    return
  end

  local text = vim.api.nvim_buf_get_lines(buf, mouse.line - 1, mouse.line, false)[1] or ""
  local function is_word(i)
    local byte = text:byte(i)
    return byte ~= nil and (byte >= 0x80 or string.char(byte):match("[%w_]") ~= nil)
  end
  if not is_word(mouse.column) then
    return
  end
  local first = mouse.column
  while is_word(first - 1) do
    first = first - 1
  end
  return { win = win, buf = buf, line = mouse.line, col = mouse.column, first = first, text = text }
end

---@param target MouseHoverTarget
local function show(target)
  local id = generation
  vim.lsp.buf_request_all(target.buf, METHOD, function(client)
    return {
      textDocument = vim.lsp.util.make_text_document_params(target.buf),
      position = {
        line = target.line - 1,
        character = vim.str_utfindex(target.text, client.offset_encoding, target.col - 1, false),
      },
    }
  end, function(results)
    if id ~= generation or not vim.api.nvim_win_is_valid(target.win) or vim.api.nvim_get_mode().mode ~= "n" then
      return
    end
    local lines = {}
    for _, response in pairs(results) do
      local contents = response.result and response.result.contents
      local part = contents and vim.lsp.util.convert_input_to_markdown_lines(contents) or {}
      if vim.trim(table.concat(part, "\n")) ~= "" then
        if #lines > 0 then
          lines[#lines + 1] = "---"
        end
        vim.list_extend(lines, part)
      end
    end
    if #lines == 0 then
      return
    end

    close()
    -- Open from the hovered window so the above/below placement is computed
    -- against it, even when the pointer is over a split that is not focused.
    vim.api.nvim_win_call(target.win, function()
      local _, win = vim.lsp.util.open_floating_preview(lines, "markdown", {
        relative = "mouse",
        focus = false,
        close_events = {}, -- closing is driven from here instead
        max_width = 90,
        max_height = 24,
      })
      float_win = win
      for _, key in ipairs({ "q", "<Esc>" }) do
        vim.keymap.set("n", key, close, { buffer = vim.api.nvim_win_get_buf(win), nowait = true, desc = "Close hover docs" })
      end
    end)
    shown, pending = target, nil
  end)
end

local function on_mouse_move()
  if is_pinned() then
    return
  end
  local mouse = vim.fn.getmousepos()
  local open = M.is_open()

  -- Pointer is on the popup itself, or still on the symbol it documents: keep it.
  local target = target_at(mouse)
  if open and (mouse.winid == float_win or same(target, shown)) then
    hide_timer:stop()
    cancel_pending()
    return
  end

  if open and not hide_timer:is_active() then
    hide_timer:start(HIDE_DELAY, 0, vim.schedule_wrap(close))
  end

  if same(target, pending) then
    return
  end
  cancel_pending()
  if target then
    pending = target
    show_timer:start(
      SHOW_DELAY,
      0,
      vim.schedule_wrap(function()
        show(target)
      end)
    )
  end
end

local function dismiss()
  cancel_pending()
  close()
end

vim.o.mousemoveevent = true
vim.keymap.set("n", "<MouseMove>", on_mouse_move, { desc = "Hover docs under mouse pointer" })

local group = vim.api.nvim_create_augroup("mouse-hover", { clear = true })

vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "CmdlineEnter", "WinEnter", "BufEnter", "FocusLost" }, {
  group = group,
  desc = "Dismiss mouse hover docs once the keyboard takes over",
  callback = function()
    if is_pinned() then
      -- Clicked into the popup: keep it, and stop the pointer from closing it
      hide_timer:stop()
      cancel_pending()
    else
      dismiss()
    end
  end,
})

vim.api.nvim_create_autocmd("WinScrolled", {
  group = group,
  desc = "Dismiss mouse hover docs when the text under them scrolls",
  callback = function()
    for win in pairs(vim.v.event) do
      -- Scrolling the popup itself is fine
      if win ~= "all" and tonumber(win) ~= float_win then
        dismiss()
        return
      end
    end
  end,
})

return M
