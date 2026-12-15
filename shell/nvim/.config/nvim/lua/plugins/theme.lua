return {
  {
    "loctvl842/monokai-pro.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      filter = "octagon",
      override = function(c)
        local sb = (c.sideBar and c.sideBar.background) or c.editor.background
        local border = (c.sideBar and c.sideBar.border) or c.base.dimmed4
        return {
          Directory = { fg = c.base.cyan, bg = "NONE" },
          NormalFloat = { bg = sb },
          FloatBorder = { fg = c.base.dimmed3, bg = sb },
          SnacksNormal = { bg = sb },
          SnacksNormalNC = { bg = sb },
          SnacksPickerList = { bg = sb },
          SnacksPickerInput = { bg = sb },
          SnacksPickerInputBorder = { fg = c.base.dimmed3, bg = sb },
          WinSeparator = { fg = border },
          Pmenu = { fg = c.editor.foreground, bg = sb },
          PmenuSel = { fg = c.base.yellow, bg = c.base.dimmed4, bold = true },
          PmenuSbar = { bg = c.editor.background },
          PmenuThumb = { bg = c.base.dimmed3 },
          PmenuKind = { fg = c.base.cyan, bg = sb },
          PmenuExtra = { fg = c.base.dimmed2, bg = sb },
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "monokai-pro-octagon",
    },
  },
}
