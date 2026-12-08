return {
  "folke/sidekick.nvim",
  opts = {
    cli = {
      win = {
        layout = "right",
        split = {
          -- <= 1 is a fraction of the editor width, > 1 is a fixed column count (default: 80)
          width = 0.4,
        },
      },
    },
  },
}
