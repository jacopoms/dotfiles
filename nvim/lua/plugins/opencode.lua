-- opencode CLI integration, used where Claude Code isn't installed (see config/ai_cli.lua).
-- Mirrors the claudecode <leader>a keymaps. Edits open as diffs: da accept, dr reject.
local CMD = "opencode"
local TERM_OPTS = { win = { position = "right", width = 0.40, enter = false } }

local function terminal()
  return require("snacks.terminal")
end

return {
  "nickjvandyke/opencode.nvim",
  -- Track main for OpenCode v2 support; stable releases (1.0.x) only support v1.
  cond = require("config.ai_cli") == "opencode",
  keys = {
    { "<leader>a", "", desc = "+ai", mode = { "n", "v" } },
    {
      "<leader>ac",
      function()
        terminal().toggle(CMD, TERM_OPTS)
      end,
      desc = "Toggle opencode",
    },
    {
      "<leader>af",
      function()
        terminal().get(CMD, TERM_OPTS):focus()
      end,
      desc = "Focus opencode",
    },
    {
      "<leader>ab",
      function()
        require("opencode").prompt("@buffer ")
      end,
      desc = "Add current buffer",
    },
    {
      "<leader>as",
      function()
        require("opencode").prompt("@this ")
      end,
      mode = "v",
      desc = "Send to opencode",
    },
    {
      "<leader>aq",
      function()
        require("opencode").ask("@this: ")
      end,
      mode = { "n", "x" },
      desc = "Ask opencode",
    },
    {
      "<leader>ap",
      function()
        require("opencode").select()
      end,
      mode = { "n", "x" },
      desc = "opencode actions",
    },
  },
  config = function()
    ---@type opencode.Opts
    vim.g.opencode_opts = {
      server = {
        start = function()
          terminal().open(CMD, TERM_OPTS)
        end,
      },
    }
    vim.o.autoread = true -- reload buffers opencode edits

    -- opencode.nvim hard-codes a side-by-side diff (`vert diffpatch`). Move the proposed
    -- version (`<file>.new`) below the original to match claudecode's horizontal layout.
    -- diffpatch names the buffer after creating it, so hook the rename rather than BufWinEnter.
    vim.api.nvim_create_autocmd("BufFilePost", {
      group = vim.api.nvim_create_augroup("opencode_horizontal_diff", { clear = true }),
      pattern = "*.new",
      callback = function()
        local win = vim.api.nvim_get_current_win()
        vim.schedule(function()
          local in_diff_pair = vim.api.nvim_win_is_valid(win)
            and vim.wo[win].diff
            and #vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(win)) == 2
          if in_diff_pair then
            vim.api.nvim_win_call(win, function()
              vim.cmd("wincmd J")
            end)
          end
        end)
      end,
    })
  end,
}
