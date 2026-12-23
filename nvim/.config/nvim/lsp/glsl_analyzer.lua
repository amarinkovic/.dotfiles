--- https://github.com/neovim/nvim-lspconfig/blob/master/lsp/glsl_analyzer.lua

---@brief
---
--- https://github.com/nolanderc/glsl_analyzer
---
--- Language server for GLSL

return {
  cmd = { "glsl_analyzer" },
  -- .vert, .frag, .geom, .comp, .tesc and .tese are all detected as "glsl"
  filetypes = { "glsl" },
  root_markers = { ".git" },
}
