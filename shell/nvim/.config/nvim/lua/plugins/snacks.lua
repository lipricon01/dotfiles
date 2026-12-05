return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            exclude = { "*.meta" },
          },
          files = {
            exclude = { "*.meta" },
          },
        },
      },
    },
  },
}
