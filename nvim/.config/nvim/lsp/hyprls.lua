return {
  cmd = { "hyprls", "--stdio" },
  filetypes = { "hyprlang" },
  root_markers = { ".git" },
  settings = {
    hyprls = {
      preferIgnoreFile = false,
      ignore = { "hyprlock.conf", "hypridle.conf" },
    },
  },
}
