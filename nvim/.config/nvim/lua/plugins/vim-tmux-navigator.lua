-- <C-h/j/k/l> move between nvim windows and, at the edge, into the next
-- terminal pane: tmux via vim-tmux-navigator, Rex via its CLI. <C-\> goes to
-- the previous window. Rex's side lives in ~/.config/rex/init.lua (navigate).
vim.g.tmux_navigator_no_mappings = 1
vim.pack.add({ "https://github.com/christoomey/vim-tmux-navigator" })

local in_tmux = vim.env.TMUX ~= nil and vim.env.TMUX ~= ""
local rex_block = vim.env.REX_BLOCK

local function rex_nav(wincmd, direction)
  return function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(wincmd)
    if win ~= vim.api.nvim_get_current_win() or not rex_block then return end
    local rex = vim.fn.exepath("rex")
    if rex == "" then return end
    vim.system({ rex, "api", "call", "-s", rex_block, "session.focus_direction",
      vim.json.encode({ direction = direction }) })
  end
end

local maps = {
  { "<C-h>", "h", "left",  "TmuxNavigateLeft" },
  { "<C-j>", "j", "down",  "TmuxNavigateDown" },
  { "<C-k>", "k", "up",    "TmuxNavigateUp" },
  { "<C-l>", "l", "right", "TmuxNavigateRight" },
}
for _, m in ipairs(maps) do
  local rhs = in_tmux and ("<cmd>" .. m[4] .. "<cr>") or rex_nav(m[2], m[3])
  vim.keymap.set("n", m[1], rhs, { silent = true, desc = "Navigate " .. m[3] })
end
vim.keymap.set("n", "<C-\\>", in_tmux and "<cmd>TmuxNavigatePrevious<cr>" or "<cmd>wincmd p<cr>",
  { silent = true, desc = "Navigate to previous window" })
