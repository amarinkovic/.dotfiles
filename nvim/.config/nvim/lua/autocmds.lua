----------------=[ Auto-commands ]=- ------------------------------------------------------------

-- highlight text briefly when yanking
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- General LSP key mappings
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP Keybinds",
  group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
  callback = function(args)
    local buf = args.buf
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "Go to Definition" })
    vim.keymap.set("n", "<leader>gI", vim.lsp.buf.implementation, { buffer = buf, desc = "Go to Implementation" })
    vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, { buffer = buf, desc = "Go to References" })
    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { buffer = buf, desc = "Code Action" })
    vim.keymap.set({ "n", "v" }, "<leader>rn", vim.lsp.buf.rename, { buffer = buf, desc = "Rename" })
    vim.keymap.set("n", "<leader>th", function()
      local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
      vim.lsp.inlay_hint.enable(not enabled, { bufnr = buf })
    end, { buffer = buf, desc = "Toggle Inlay Hints" })
  end,
})

-- no auto commenting on new lines
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_auto_comment", { clear = true }),
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})

-- On idle: show diagnostic float + highlight LSP references under cursor
local cursor_hold_group = vim.api.nvim_create_augroup("CursorHoldActions", { clear = true })

vim.api.nvim_create_autocmd("CursorHold", {
  group = cursor_hold_group,
  desc = "Show diagnostics and highlight LSP references on idle",
  callback = function()
    -- Only open the float when there's actually a diagnostic on this line,
    -- otherwise CursorHold would spam an (empty) floating window every time
    -- the cursor idles anywhere in the buffer.
    -- Mouse movement also re-arms CursorHold; don't let the diagnostic float
    -- replace hover docs the pointer is currently showing (lua/mouse-hover.lua).
    if
      not vim.b.diagnostic_float_off
      and not require("mouse-hover").is_open()
      and #vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 }) > 0
    then
      -- Remember the window so <Esc> can close it, see lua/keymaps.lua
      local _, win = vim.diagnostic.open_float(nil, { scope = "cursor", focus = false })
      vim.g.diagnostic_float_win = win
    end
    local clients = vim.lsp.get_clients({ bufnr = 0, method = "textDocument/documentHighlight" })
    if #clients > 0 then
      vim.lsp.buf.document_highlight()
    end
  end,
})

vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter" }, {
  group = cursor_hold_group,
  desc = "Clear LSP reference highlights on cursor move or entering insert mode",
  callback = function()
    vim.lsp.buf.clear_references()
    vim.b.diagnostic_float_off = nil
  end,
})

vim.api.nvim_create_user_command("DiffClipboard", function()
  vim.cmd("vnew")
  vim.cmd("setlocal buftype=nofile bufhidden=wipe noswapfile")
  vim.api.nvim_paste(vim.fn.getreg("+"), true, -1)
  vim.cmd("diffthis")
  vim.cmd("wincmd p")
  vim.cmd("diffthis")
end, {})

--------------------------------------------------------------------------------------------------
