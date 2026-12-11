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

-- Focus panes, vim-tmux-navigator style: when the focused pane runs (n)vim
-- or fzf, pass the key through so the program moves between its own splits;
-- otherwise move Rex focus.
local function runs_vim(ctx)
  local p = ctx.block_id and rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
  local fg = p and p.foreground
  if not fg then return false end
  for _, s in ipairs({ fg.name or "", (fg.path or ""):match("[^/]*$") }) do
    s = s:gsub("^g", "")
    if s == "fzf" or s == "view" or s:match("^l?n?vim?x?$") or s:match("^n?vim?x?diff$") then
      return true
    end
  end
  return false
end

rex.action{
  name  = "navigate",
  title = "Navigate Panes (vim-aware)",
  args  = { direction = "string", key = "string" },
  run   = function(ctx, args)
    if runs_vim(ctx) then
      rex.client.queue("pane.send_key", { key = args.key })
    else
      rex.client.queue("pane.focus", { direction = args.direction })
    end
  end,
}

rex.bind("ctrl+h", "navigate", { direction = "left",  key = "ctrl+h" })
rex.bind("ctrl+j", "navigate", { direction = "down",  key = "ctrl+j" })
rex.bind("ctrl+k", "navigate", { direction = "up",    key = "ctrl+k" })
rex.bind("ctrl+l", "navigate", { direction = "right", key = "ctrl+l" })
-- ctrl+l is taken by focus, so ctrl+shift+l sends the shell's clear-screen key.
rex.bind("ctrl+shift+l", "pane.send_key", { key = "ctrl+l" })

-- tmux's default prefix+arrow: always moves Rex focus, even out of vim.
rex.bind("`>left",  "pane.focus", { direction = "left" })
rex.bind("`>down",  "pane.focus", { direction = "down" })
rex.bind("`>up",    "pane.focus", { direction = "up" })
rex.bind("`>right", "pane.focus", { direction = "right" })

-- Tabs
rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")
rex.bind("`>,", "client.tab.rename") -- tmux's default prefix+,
