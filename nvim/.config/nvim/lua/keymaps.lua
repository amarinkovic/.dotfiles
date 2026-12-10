----------------=[ Keymaps ]=- -----------------------------------------------------------
--
-- <leader>/        toggle comment (line / visual)
-- <leader>p        paste over selection without yanking
-- <leader>s        substitute word under cursor (global, case-sensitive)
-- <leader>nn       dismiss Noice notifications
-- <leader>,        group number digits with _ (1234567 -> 1_234_567)
-- <Esc>            clear search highlights + dismiss diagnostic float + clear multicursors
--                  (<C-l> is taken by vim-tmux-navigator)
--
-- Navigation
--   U              redo
--   ]q / [q        next/prev quickfix item
--
-- Splits
--   = / -          widen / narrow vertical split
--
-- Quickfix
--   <leader>qf     open quickfix list
--   <leader>qq     close quickfix list
--   <leader>qd     load workspace diagnostics (same set lualine counts)
--   <leader>qe     load workspace diagnostics, errors only
--   ]q / [q        next / prev item
--
-----------------------------------------------------------------------------------------------

-- Clear search highlights, extra cursors and the idle diagnostic float on <Esc>.
-- Multicursors are cleared here because vim-tmux-navigator owns <C-l>.
-- The float is opened with focus = false, so <Esc> never reaches it; close it by
-- window id instead and suppress the next CursorHold, which would otherwise
-- reopen it after 'updatetime' without the cursor having moved.
local mcursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
vim.keymap.set("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, mcursor_ns, 0, -1)
  local win = vim.g.diagnostic_float_win
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
    vim.b.diagnostic_float_off = true
  end
  vim.g.diagnostic_float_win = nil
end)

vim.keymap.set({ "n", "v" }, "H", "^")
vim.keymap.set({ "n", "v" }, "L", "$")

-- Move selected lines up/down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- stylua: ignore start
vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Paste over selection" })
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute current word" })
-- stylua: ignore end

-- Comment lines out
vim.keymap.set("n", "<leader>/", "gcc", { desc = "toggle comment", remap = true })
vim.keymap.set("v", "<leader>/", "gc", { desc = "toggle comment", remap = true })

-- Redo
vim.keymap.set("n", "U", "<c-r>")

-- Noice dismiss
vim.keymap.set("n", "<leader>nn", ":Noice dismiss<CR>")

-- Toggle line wrap
vim.keymap.set("n", "<M-z>", "<cmd>set wrap!<CR>", { desc = "Toggle wrap" })

-- Resize panes
vim.keymap.set("n", "=", [[<cmd>vertical resize +5<cr>]], { desc = "Widen split" })
vim.keymap.set("n", "-", [[<cmd>vertical resize -5<cr>]], { desc = "Narrow split" })
vim.keymap.set("n", "+", [[<cmd>horizontal resize +2<cr>]]) -- make the window bigger horizontally by pressing shift and =
vim.keymap.set("n", "_", [[<cmd>horizontal resize -2<cr>]]) -- make the window smaller horizontally by pressing shift and -

-- Quickfix list
vim.keymap.set("n", "<leader>qf", "<cmd>copen<CR>", { desc = "Show quick-fix list" })
vim.keymap.set("n", "<leader>qq", "<cmd>cclose<CR>", { desc = "Close quick-fix list" })
vim.keymap.set("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next in quick-fix list" })
vim.keymap.set("n", "[q", "<cmd>cprev<CR>zz", { desc = "Previous in quick-fix list" })

-- Diagnostics -> quickfix list. Pulls from the same store lualine's
-- nvim_workspace_diagnostic counts, so the item count matches the statusline.
vim.keymap.set("n", "<leader>qd", vim.diagnostic.setqflist, { desc = "Diagnostics to quick-fix list" })

vim.keymap.set("n", "<leader>qe", function()
  vim.diagnostic.setqflist({ severity = vim.diagnostic.severity.ERROR })
end, { desc = "Errors to quick-fix list" })

-----------------------------------------------------------------------------------------------

local function copy_ref(opts)
	-- "%" is the current buffer's file name; ":." makes it relative to the cwd
	local path = vim.fn.expand("%:.")
	-- ref is what ends up in the clipboard; start with just the path
	local ref = path

	if opts.visual then
		-- '< and '> are only set after leaving visual mode, so read the live selection:
		-- "v" is the line where visual mode was started (the anchor)
		local start_line = vim.fn.line("v")
		-- "." is the line the cursor is on now (the moving end of the selection)
		local end_line = vim.fn.line(".")
		-- if the selection was made upward, swap so start is always the smaller line
		if start_line > end_line then
			start_line, end_line = end_line, start_line
		end
		-- append the range, e.g. "lua/config/keymaps.lua:1:23"
		ref = path .. ":" .. start_line .. ":" .. end_line
	end

	-- write ref into the "+" register, which is the system clipboard
	vim.fn.setreg("+", ref)
	-- show a confirmation message with what was copied
	vim.notify("Copied: " .. ref)
end

-- normal mode: copy just the file path
vim.keymap.set("n", "Y", function() copy_ref({}) end, { desc = "Copy file path" })

-- visual mode: copy the file path plus the selected line range
vim.keymap.set("v", "Y", function() copy_ref({ visual = true }) end, { desc = "Copy file path with line range" })

-----------------------------------------------------------------------------------------------

-- TODO comments -> quickfix list. Same as :TodoQuickFix, except Foundry projects
-- keep their dependencies as git submodules in lib/, so those TODOs belong to
-- someone else. (node_modules-style deps are gitignored, which ripgrep already skips.)
vim.keymap.set("n", "<leader>qt", function()
  local root = vim.fs.root(vim.uv.cwd(), "foundry.toml")
  local deps = root and (vim.fs.joinpath(root, "lib") .. "/") or nil

  require("todo-comments.search").search(function(results)
    if deps then
      results = vim.tbl_filter(function(item)
        return not vim.startswith(item.filename, deps)
      end, results)
    end
    vim.fn.setqflist({}, " ", { title = "Todo", id = "$", items = results })
    vim.cmd("copen")
    local win = vim.fn.getqflist({ winid = true })
    if win.winid ~= 0 then
      require("todo-comments.highlight").attach(win.winid, true)
    end
  end)
end, { desc = "TODO comments to quick-list" })

-----------------------------------------------------------------------------------------------

-- Group the digits of the number under (or after) the cursor with underscores,
-- e.g. 1234567890 -> 1_234_567_890. Existing underscores are stripped first,
-- so it's safe to re-run after editing the number.
vim.keymap.set("n", "<leader>,", function()
  local line = vim.api.nvim_get_current_line()
  local col = vim.fn.col(".")

  -- like <C-a>: use the number under the cursor, or the next one on the line
  for s, num, e in line:gmatch("()([%d_]*%d[%d_]*)()") do
    if e > col then
      local grouped = num:gsub("_", ""):reverse():gsub("(%d%d%d)", "%1_"):reverse():gsub("^_", "")
      vim.api.nvim_set_current_line(line:sub(1, s - 1) .. grouped .. line:sub(e))
      vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), s - 1 })
      return
    end
  end
end, { desc = "Group number digits with _" })

-----------------------------------------------------------------------------------------------
