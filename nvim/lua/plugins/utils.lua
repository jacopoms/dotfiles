return {
  { "nvim-tree/nvim-web-devicons" },
  {
    "uga-rosa/ccc.nvim",
    opts = {
      -- Your preferred settings
      -- Example: enable highlighter
      highlighter = {
        auto_enable = true,
        lsp = true,
      },
    },
  },
  {
    "norcalli/nvim-colorizer.lua",
    lazy = false,
    opts = {},
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {}, -- this is equalent to setup({}) function
  },
  {
    "cappyzawa/trim.nvim",
    opts = {},
  },
  {
    "kosayoda/nvim-lightbulb",
    opts = {
      autocmd = { enabled = true },
    },
  },
  {
    "amrbashir/nvim-docs-view",
    lazy = true,
    cmd = "DocsViewToggle",
    opts = {
      position = "right",
      width = 60,
    },
    keys = {
      {
        "<leader>cg",
        "<cmd>DocsViewToggle<CR>",
        noremap = true,
        desc = "Toggle docs view sidebar",
      },
    },
  },
  {
    "m4xshen/hardtime.nvim",
    lazy = false,
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      -- Keep the mouse on everywhere (default true turns it off in normal buffers,
      -- which blocks dragging split separators such as the Claude pane's).
      disable_mouse = false,
      restricted_keys = {
        ["h"] = { "x" },
        ["j"] = { "x" },
        ["k"] = { "x" },
        ["l"] = { "x" },
      },
    },
  },
}
