-- loaded before nvim-dap (alphabetical), which relies on it
vim.pack.add({ { src = "https://github.com/mason-org/mason.nvim", version = vim.version.range("2") } })

require("mason").setup({ ui = { border = "rounded" } })
