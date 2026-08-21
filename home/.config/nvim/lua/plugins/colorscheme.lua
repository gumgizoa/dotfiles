return {
  {
    'rose-pine/neovim',
    lazy = false,
    priority = 1000,
    name = 'rose-pine',
    config = function()
      require('rose-pine').setup({
        dark_variant = 'moon',
        dim_inactive_windows = false,
        extend_background_behind_borders = false,
        styles = {
          italic = false,
          transparency = vim.uv.os_uname().sysname == 'Darwin'
            or string.find(vim.uv.os_uname().sysname, 'Windows') ~= nil
            or string.find(vim.uv.os_uname().release, 'WSL') ~= nil,
        },
      })

      vim.cmd('colorscheme rose-pine')

      -- VS Code "Dark+" editor chrome: background, gutter, statusline, tabs,
      -- popups, search/selection. Overrides rose-pine's own background.
      -- Source: user-provided Dark+ theme JSON ("colors"), alpha colors
      -- pre-blended onto their base since terminal highlights have no alpha.
      local ui_colors = {
        Normal = { fg = '#d4d4d4', bg = '#1e1e1e' },
        NormalNC = { fg = '#d4d4d4', bg = '#1e1e1e' },
        NormalFloat = { fg = '#cccccc', bg = '#252526' },
        FloatBorder = { fg = '#303031', bg = '#252526' },
        LineNr = { fg = '#858585', bg = '#1e1e1e' },
        CursorLineNr = { fg = '#c6c6c6', bg = '#1e1e1e' },
        CursorLine = { bg = '#282828' },
        SignColumn = { bg = '#1e1e1e' },
        Visual = { bg = '#264f78' },
        VisualNOS = { bg = '#264f78' },
        Search = { fg = '#d4d4d4', bg = '#623314' },
        IncSearch = { fg = '#ffffff', bg = '#515c6a' },
        CurSearch = { fg = '#ffffff', bg = '#515c6a' },
        Pmenu = { fg = '#d4d4d4', bg = '#252526' },
        PmenuSel = { fg = '#ffffff', bg = '#04395e' },
        PmenuSbar = { bg = '#252526' },
        PmenuThumb = { bg = '#454545' },
        StatusLine = { fg = '#ffffff', bg = '#007acc' },
        StatusLineNC = { fg = '#cccccc', bg = '#007acc' },
        TabLine = { fg = '#969696', bg = '#2d2d2d' },
        TabLineSel = { fg = '#adadad', bg = '#222222' },
        TabLineFill = { bg = '#252526' },
        WinSeparator = { fg = '#444444', bg = 'NONE' },
        MatchParen = { bg = '#3a3d41' },
        Whitespace = { fg = '#3e3e3e' },
        -- NOTE: Snacks Explorer reuses NonText for dimmed/untracked entries,
        -- so this needs to stay legible, unlike EndOfBuffer/Whitespace.
        NonText = { fg = '#8c8c8c' },
        EndOfBuffer = { fg = '#1e1e1e' },
        DiagnosticError = { fg = '#f14c4c' },
        DiagnosticWarn = { fg = '#cca700' },
        DiagnosticInfo = { fg = '#3794ff' },
        DiagnosticHint = { fg = '#b0b0b0' },
        -- dimmed directory path in the Snacks picker
        SnacksPickerDir = { fg = '#858585' },
      }

      for group, hl in pairs(ui_colors) do
        vim.api.nvim_set_hl(0, group, hl)
      end

      -- VS Code "Dark+" token colors.
      -- Source: user-provided Dark+ theme JSON (tokenColors).
      local vscode_comment = '#6A9955'
      local vscode_string = '#CE9178'
      local vscode_number = '#B5CEA8'
      local vscode_keyword = '#569CD6'
      local vscode_function = '#DCDCAA'
      local vscode_type = '#4EC9B0'
      local vscode_variable = '#9CDCFE'

      local token_colors = {
        -- comments / docstrings (VS Code highlights Python docstrings as comments)
        Comment = vscode_comment,
        ['@comment'] = vscode_comment,
        ['@string.documentation'] = vscode_comment,

        -- strings / numbers
        String = vscode_string,
        ['@string'] = vscode_string,
        Number = vscode_number,
        ['@number'] = vscode_number,
        ['@number.float'] = vscode_number,

        -- keywords, control flow, logical operators, None/True/False
        Keyword = vscode_keyword,
        ['@keyword'] = vscode_keyword,
        ['@keyword.function'] = vscode_keyword,
        ['@keyword.return'] = vscode_keyword,
        ['@keyword.import'] = vscode_keyword,
        ['@keyword.conditional'] = vscode_keyword,
        ['@keyword.repeat'] = vscode_keyword,
        ['@keyword.exception'] = vscode_keyword,
        ['@keyword.operator'] = vscode_keyword,
        ['@keyword.coroutine'] = vscode_keyword,
        ['@boolean'] = vscode_keyword,
        ['@constant.builtin'] = vscode_keyword,

        -- function / method names
        Function = vscode_function,
        ['@function'] = vscode_function,
        ['@function.call'] = vscode_function,
        ['@function.method'] = vscode_function,
        ['@function.method.call'] = vscode_function,
        ['@function.builtin'] = vscode_function,
        ['@lsp.type.function'] = vscode_function,
        ['@lsp.type.method'] = vscode_function,

        -- class / type names
        Type = vscode_type,
        ['@type'] = vscode_type,
        ['@type.builtin'] = vscode_type,
        ['@constructor'] = vscode_type,
        ['@lsp.type.class'] = vscode_type,

        -- variables, parameters, self/cls
        Identifier = vscode_variable,
        ['@variable'] = vscode_variable,
        ['@variable.builtin'] = vscode_variable,
        ['@variable.parameter'] = vscode_variable,
        ['@variable.member'] = vscode_variable,
        ['@property'] = vscode_variable,
        ['@lsp.type.variable'] = vscode_variable,
        ['@lsp.type.parameter'] = vscode_variable,
        -- pyright/basedpyright's non-standard semantic token types
        ['@lsp.type.selfParameter'] = vscode_variable,
        ['@lsp.type.clsParameter'] = vscode_variable,
      }

      for group, fg in pairs(token_colors) do
        vim.api.nvim_set_hl(0, group, { fg = fg })
      end
    end,
  },
}
