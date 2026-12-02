return {
  -- JetBrains' kotlin-lsp, installed by Mason as `intellij-server`
  cmd = { "intellij-server", "--stdio" },
  filetypes = { "kotlin" },
  root_markers = { "settings.gradle", "settings.gradle.kts", "pom.xml", "build.gradle", "build.gradle.kts", "workspace.json" },
  init_options = {
    storagePath = vim.fn.stdpath("data") .. "/kotlin-language-server",
  },
}
