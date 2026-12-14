-- WezTerm API types for lua_ls, loaded by lazydev only in files that
-- `require("wezterm")` (the ~/.config/wezterm config). Annotate with:
--   local wezterm = require("wezterm") --[[@as Wezterm]]
return {
  { "DrKJeff16/wezterm-types", lazy = true },
  {
    "folke/lazydev.nvim",
    -- opts function: LazyVim already sets `library`, and lazy.nvim would
    -- replace (not merge) the list if it were given as a plain table.
    opts = function(_, opts)
      opts.library = opts.library or {}
      table.insert(opts.library, { path = "wezterm-types", mods = { "wezterm" } })
    end,
  },
}
