-- ARCHAS rustic palette, same values as the bar, terminal and menu.
vim.cmd.highlight("clear")
vim.g.colors_name = "archas"
vim.o.background = "dark"

local palette = {
    background = "#10160f",
    surface    = "#1b3020",
    selection  = "#24402a",
    dim        = "#6f7d68",
    text       = "#d8cfb4",
    bright     = "#ece3c8",
    moss       = "#9dbb7f",
    rust       = "#cf6a4c",
    amber      = "#d9a441",
    teal       = "#7fa3a0",
    mauve      = "#b58a9c",
}

local groups = {
    Normal       = { fg = palette.text, bg = palette.background },
    NormalFloat  = { fg = palette.text, bg = palette.surface },
    FloatBorder  = { fg = palette.bright, bg = palette.surface },
    CursorLine   = { bg = palette.surface },
    ColorColumn  = { bg = palette.surface },
    Visual       = { bg = palette.selection },
    LineNr       = { fg = palette.dim },
    CursorLineNr = { fg = palette.bright, bold = true },
    SignColumn   = { bg = palette.background },
    StatusLine   = { fg = palette.bright, bg = palette.selection },
    StatusLineNC = { fg = palette.dim, bg = palette.surface },
    WinSeparator = { fg = palette.selection },
    Pmenu        = { fg = palette.text, bg = palette.surface },
    PmenuSel     = { fg = palette.bright, bg = palette.selection },
    Search       = { fg = palette.background, bg = palette.amber },
    IncSearch    = { fg = palette.background, bg = palette.moss },
    MatchParen   = { fg = palette.bright, bold = true, underline = true },
    Directory    = { fg = palette.moss },
    Title        = { fg = palette.bright, bold = true },
    NonText      = { fg = palette.dim },
    ErrorMsg     = { fg = palette.rust },
    WarningMsg   = { fg = palette.amber },

    Comment      = { fg = palette.dim, italic = true },
    Constant     = { fg = palette.amber },
    String       = { fg = palette.moss },
    Identifier   = { fg = palette.text },
    Function     = { fg = palette.bright },
    Statement    = { fg = palette.teal },
    PreProc      = { fg = palette.mauve },
    Type         = { fg = palette.teal },
    Special      = { fg = palette.mauve },
    Delimiter    = { fg = palette.text },
    Todo         = { fg = palette.background, bg = palette.amber, bold = true },

    DiagnosticError = { fg = palette.rust },
    DiagnosticWarn  = { fg = palette.amber },
    DiagnosticInfo  = { fg = palette.teal },
    DiagnosticHint  = { fg = palette.dim },

    Added   = { fg = palette.moss },
    Changed = { fg = palette.amber },
    Removed = { fg = palette.rust },
}

for name, style in pairs(groups) do
    vim.api.nvim_set_hl(0, name, style)
end
