-- Claude Code CLI integration: runs Claude in a terminal split and shows its edits as Neovim diffs.
return {
  "coder/claudecode.nvim",
  cond = require("config.ai_cli") == "claude",
  opts = {
    terminal = {
      split_width_percentage = 0.40, -- terminal width (default 0.30)
      diff_split_width_percentage = 0.25, -- terminal width while a diff is open
    },
  },
}
