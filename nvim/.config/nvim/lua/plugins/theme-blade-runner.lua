vim.pack.add({ { src = "https://github.com/alibi85/blade-runner.nvim", name = "blade-runner" } })

require("blade-runner").setup({
    rainbow_brackets = true, -- Tree-sitter bracket colors
    sql_strings = true,      -- bold SQL keywords inside strings
    transparent = false,     -- keep false if using Ghostty bloom shader (#141A28 check)
    terminal_colors = true,  -- set vim.g.terminal_color_0..15
    on_highlights = nil,     -- function(highlights, palette) end
})

