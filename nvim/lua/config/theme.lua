-- Neovim sets 'background' from the terminal's background colour at startup,
-- and again whenever the terminal reports a theme change (DEC mode 2031),
-- so following 'background' is enough to track the macOS appearance.

local group = vim.api.nvim_create_augroup('lex.theme', { clear = true })

-- reset highlights for lsp-saga diagnostics and floats
vim.api.nvim_create_autocmd('ColorScheme', {
    group = group,
    pattern = 'gruvbox-material',
    callback = function()
        vim.api.nvim_set_hl(0, 'DiagnosticError', { link = 'Red' })
        vim.api.nvim_set_hl(0, 'DiagnosticHint', { link = 'Green' })
        vim.api.nvim_set_hl(0, 'DiagnosticWarn', { link = 'Yellow' })
        vim.api.nvim_set_hl(0, 'NormalFloat', { bg = 'none', fg = '#d4be98' })
        vim.api.nvim_set_hl(0, 'FloatBorder', { bg = 'none', fg = '#d4be98' })
    end,
})

local function apply()
    local name = vim.o.background == 'dark' and 'gruvbox-material' or 'github_light'
    -- loading a colorscheme resets 'background', so skip if it's already active
    if vim.g.colors_name ~= name then vim.cmd.colorscheme(name) end
end

vim.api.nvim_create_autocmd('OptionSet', {
    group = group,
    pattern = 'background',
    nested = true, -- so the ColorScheme autocmd above fires
    callback = apply,
})

apply()
