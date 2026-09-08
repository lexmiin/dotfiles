-- Both themes load at startup; config/theme.lua picks one from 'background'.
return {
    -- light theme
    {
        'projekt0n/github-nvim-theme',
        name = 'github-theme',
        lazy = false,
        priority = 1000,
    },
    -- dark theme
    {
        'sainnhe/gruvbox-material',
        lazy = false,
        priority = 1000,
        init = function()
            vim.g.gruvbox_material_background = 'hard'
            vim.g.gruvbox_material_better_performance = 1
            vim.g.gruvbox_material_colors_override = { bg0 = { '#171819', '234' } }
            vim.g.gruvbox_material_visual = 'blue background'
            vim.g.gruvbox_material_diagnostic_virtual_text = 'colored'
            vim.g.gruvbox_material_diagnostic_line_highlight = 1
            vim.g.gruvbox_material_enable_bold = 1
            vim.g.gruvbox_material_float_style = 'dim'
        end,
    },
}
