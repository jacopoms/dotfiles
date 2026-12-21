-- Claude Code CLI integration: runs Claude in a terminal split and shows its edits as Neovim diffs.
return {
  "coder/claudecode.nvim",
  cond = require("config.ai_cli") == "claude",
  init = function()
    -- The unified diff ships fixed dark-theme colors; reuse the colorscheme's diff colors instead
    -- so it follows the light/dark switch. Re-applied on ColorScheme because it clears highlights.
    local function link_diff_highlights()
      vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffAdd", { link = "DiffAdd" })
      vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffDelete", { link = "DiffDelete" })
      vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffAddSign", { link = "GitSignsAdd" })
      vim.api.nvim_set_hl(0, "ClaudeCodeInlineDiffDeleteSign", { link = "GitSignsDelete" })
    end
    link_diff_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("claudecode_diff_colors", { clear = true }),
      callback = link_diff_highlights,
    })
  end,
  -- a new line
  opts = {
    terminal = {
      split_width_percentage = 0.40, -- terminal width (default 0.30)
      -- diff_split_width_percentage = 0.25, -- terminal width while a diff is open
    },
    diff_opts = {
      -- How proposed edits are shown:
      --   "vertical"   (default) old and new side by side
      --   "horizontal" old above new
      --   "unified"    one buffer, removed lines (red) interleaved with added lines (green), VS Code style
      layout = "unified",
      open_in_new_tab = true, -- open each diff in its own tab (default false: split the current tab)
    },
  },
}
