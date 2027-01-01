return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      on_colors = function(c)
        c.bg = "#05070d"
        c.bg_dark = "#05070d"
        c.bg_float = "#0b0f1a"
        c.bg_sidebar = "#05070d"
        c.bg_statusline = "#0b0f1a"
        c.fg = "#f2dcc4"
        c.blue = "#e08060"
        c.blue1 = "#f0a070"
        c.cyan = "#ffd0a8"
        c.magenta = "#d9775f"
        c.purple = "#b85a42"
        c.comment = "#6b6f7e"
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
}
