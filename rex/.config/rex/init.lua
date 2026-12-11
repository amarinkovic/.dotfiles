-- Rex configuration, migrated from ~/.tmux.conf (prefix `).

-- Prefix: ` starts every sequence; `>ctrl+z sends a literal ` to the pane.
rex.bind("`>ctrl+z", "pane.send_key", { key = "`" })
rex.bind("`>r", "client.config.reload")

-- Splits
rex.bind("`>h", "pane.split", { direction = "right" })
rex.bind("`>v", "pane.split", { direction = "down" })

-- Zoom (tmux's default prefix+z)
rex.bind("`>z", "pane.zoom")

-- Resize panes
rex.bind("alt+h", "pane.resize", { amount = 2, direction = "left" })
rex.bind("alt+l", "pane.resize", { amount = 2, direction = "right" })
rex.bind("alt+k", "pane.resize", { amount = 2, direction = "up" })
rex.bind("alt+j", "pane.resize", { amount = 2, direction = "down" })

-- Focus panes (vim-tmux-navigator keys)
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })
-- ctrl+l is taken by focus, so ctrl+shift+l sends the shell's clear-screen key.
rex.bind("ctrl+shift+l", "pane.send_key", { key = "ctrl+l" })

-- Tabs
rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")
rex.bind("`>,", "client.tab.rename") -- tmux's default prefix+,
