vim.pack.add({ "https://github.com/zbirenbaum/copilot.lua" })

require("copilot").setup({
  suggestion = { enabled = false },
  panel = { enabled = false },
  -- Never attach to .env files, which hold secrets. Replaces the plugin's default
  -- check, so its buflisted/buftype conditions are repeated here.
  should_attach = function(buf, name)
    return vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and not vim.fs.basename(name):match("^%.env")
  end,
  filetypes = {
    ["*"] = true,
    -- disable for certain filetypes
    gitcommit = false,
    gitrebase = false,
    TelescopePrompt = false,
    help = false,
    svn = false,
    hgcommit = false,
  },
})
