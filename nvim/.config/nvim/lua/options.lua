----------------=[ Options ]=- --------------------------------------------------------------

vim.g.mapleader = " "

--  Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function()
  vim.opt.clipboard = "unnamedplus"
end)

vim.opt.number = true -- show line numbers
vim.opt.relativenumber = true -- use relative line numbers
vim.opt.wrap = false -- turn off line wrapping
vim.opt.ignorecase = true -- case-insensitive searching
vim.opt.smartcase = true
vim.opt.signcolumn = "yes" -- Keep signcolumn on by default
vim.opt.timeoutlen = 300 -- Decrease mapped sequence wait time
vim.opt.inccommand = "split" -- Preview substitutions live, as you type!
vim.opt.scrolloff = 10 -- Minimal number of screen lines to keep above and below the cursor.
vim.opt.updatetime = 300

-- Fallback indent defaults — vim-sleuth will override these per-file based on detected style
vim.opt.expandtab = true -- convert tabs to spaces
vim.opt.shiftwidth = 2 -- amount to indent with << and >>
vim.opt.tabstop = 2 -- spaces shown per tab
vim.opt.smartindent = true -- when going to a new line
vim.opt.cursorline = true -- show line under cursor
vim.opt.undofile = true -- persist undos between sessions
vim.opt.undodir = vim.fn.stdpath("data") .. "/undo" -- store undo files in a central location
vim.opt.breakindent = true -- keep indentation on broken down lines
vim.opt.splitright = true -- add split to the right of the current buffer
vim.opt.splitbelow = true -- add split below the current buffer
vim.opt.winborder = "rounded"

-- Diagnostic Config, see :help vim.diagnostic.Opts
vim.diagnostic.config({
  severity_sort = true,
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  },

  virtual_text = {
    source = "if_many",
    spacing = 2,
  },
})

----------------------------------------------------------------------------------------------------
