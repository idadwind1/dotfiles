return {
  {
    "catppuccin/nvim",
    opts = {
      flavour = "frappe",
      custom_highlights = function(colors)
        return {
          FloatBorder = { fg = colors.pink },
          WinSeparator = { fg = colors.pink },
          CursorLineNr = { fg = colors.pink, bold = true },
          PmenuSel = { fg = colors.base, bg = colors.pink },
          Directory = { fg = colors.pink },
          Title = { fg = colors.pink, bold = true },
          SnacksPickerBorder = { fg = colors.pink },
          SnacksPickerTitle = { fg = colors.pink, bold = true },
          SnacksDashboardHeader = { fg = colors.pink },
          SnacksDashboardKey = { fg = colors.pink },
          WhichKey = { fg = colors.pink },
          WhichKeyBorder = { fg = colors.pink },
        }
      end,
      integrations = {
        lualine = {
          all = function(colors)
            return {
              normal = {
                a = { bg = colors.pink, fg = colors.base, gui = "bold" },
                b = { bg = colors.surface0, fg = colors.pink },
              },
            }
          end,
        },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "catppuccin-frappe" },
  },
}
