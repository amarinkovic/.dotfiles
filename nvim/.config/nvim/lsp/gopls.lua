-- Root resolution taken from nvim-lspconfig's lsp/gopls.lua: files inside the module
-- cache or the Go stdlib (reached via go-to-definition) reuse the root of the gopls
-- client that is already running, instead of starting a second server rooted in the
-- dependency. See https://github.com/neovim/nvim-lspconfig/issues/804
local dirs = {}

-- Resolved asynchronously; until `go env` answers, files fall through to the markers.
local function resolve(key, envvar, subdir)
  if dirs[key] then
    return
  end
  vim.system({ "go", "env", envvar }, { text = true }, function(out)
    local res = vim.trim(out.stdout or "")
    if out.code == 0 and res ~= "" then
      dirs[key] = res .. (subdir or "")
    end
  end)
end

local function root_for(fname)
  for _, dir in pairs(dirs) do
    if vim.startswith(fname, dir) then
      local clients = vim.lsp.get_clients({ name = "gopls" })
      if #clients > 0 then
        return clients[#clients].config.root_dir
      end
    end
  end
  return vim.fs.root(fname, "go.work") or vim.fs.root(fname, "go.mod") or vim.fs.root(fname, ".git")
end

return {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_dir = function(bufnr, on_dir)
    resolve("mod_cache", "GOMODCACHE")
    resolve("std_lib", "GOROOT", "/src")
    on_dir(root_for(vim.api.nvim_buf_get_name(bufnr)))
  end,
  settings = {
    gopls = {
      semanticTokens = true,
    },
  },
}
