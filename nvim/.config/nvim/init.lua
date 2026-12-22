vim.g.start_time = vim.uv.hrtime()

----------------=[ Imports ]=---------------------------------

require("options")
require("keymaps")
require("autocmds")
require("mouse-hover")

----------------=[ Plugins ]=--------------------------------

-- Build steps for plugins that need one. Registered before any vim.pack.add()
-- so it also fires on first install (including installs from the lockfile).
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-build", { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= "install" and kind ~= "update" then
      return
    end
    if name == "telescope-fzf-native.nvim" then
      -- wait so the library exists before telescope.lua loads the extension
      local res = vim.system({ "make" }, { cwd = ev.data.path }):wait()
      if res.code ~= 0 then
        vim.notify("telescope-fzf-native: make failed\n" .. res.stderr, vim.log.levels.ERROR)
      end
    elseif name == "cord.nvim" then
      if not ev.data.active then
        vim.cmd.packadd("cord.nvim")
      end
      vim.cmd("Cord update")
    end
  end,
})

-- Load one plugin file; an error in it is reported without stopping the rest of
-- the config (remaining plugins, LSP setup) from loading.
local function load_plugin(name)
  local ok, err = xpcall(require, debug.traceback, "plugins." .. name)
  if not ok then
    vim.schedule(function()
      vim.notify("plugins." .. name .. " failed to load\n" .. err, vim.log.levels.ERROR)
    end)
  end
end

-- Colorscheme first so plugins that read highlights at setup see it
local colorscheme = "theme-catppuccin"
load_plugin(colorscheme)

for _, path in ipairs(vim.fn.glob(vim.fn.stdpath("config") .. "/lua/plugins/*.lua", false, true)) do
  local name = vim.fn.fnamemodify(path, ":t:r")
  if name ~= colorscheme then
    load_plugin(name)
  end
end

----------------=[ LSP ]=------------------------------------

-- Every server is configured by a file in lsp/; nvim-lspconfig is not used, so those
-- files are the whole config.
--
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

local lsp_files = vim.fn.glob(vim.fn.stdpath("config") .. "/lsp/*.lua", false, true)
vim.lsp.enable(vim.tbl_map(function(path)
  return vim.fn.fnamemodify(path, ":t:r")
end, lsp_files))

------------------------------------------------------------
