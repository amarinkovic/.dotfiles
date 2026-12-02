vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" })

-- Neovim advertises { utf-8, utf-16, utf-32 } and the server picks the first it
-- supports, so servers that speak utf-8 (tsgo, gopls) negotiate utf-8 while
-- utf-16-only ones (most node servers, null-ls) stay on utf-16. Two such clients
-- on one buffer interpret column numbers differently -- that is the "Position
-- Encodings" warning in ":checkhealth vim.lsp". Ask for utf-16 everywhere: it is
-- the only encoding the LSP spec makes mandatory, so every server can honour it.
--
-- blink.cmp's completion capabilities are added by its own plugin/blink-cmp.lua,
-- which merges them over whatever is set here.
vim.lsp.config("*", {
  capabilities = { general = { positionEncodings = { "utf-16" } } },
})
