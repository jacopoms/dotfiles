-- Claude Code CLI integration: runs Claude in a terminal split and shows its edits as Neovim diffs.
return {
  "coder/claudecode.nvim",
  cond = require("config.ai_cli") == "claude",
  opts = {
    terminal = {
      split_width_percentage = 0.40, -- terminal width (default 0.30)
      diff_split_width_percentage = 0.25, -- terminal width while a diff is open
    },
    diff_opts = {
      -- How proposed edits are shown:
      --   "vertical"   (default) old and new side by side
      --   "horizontal" old above new
      --   "unified"    one buffer, removed lines (red) interleaved with added lines (green), VS Code style
      layout = "horizontal",
    },
  },
}
