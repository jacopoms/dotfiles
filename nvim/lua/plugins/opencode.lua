-- opencode CLI integration, used where Claude Code isn't installed (see config/ai_cli.lua).
-- Mirrors the claudecode <leader>a keymaps. Edits open as diffs: da accept, dr reject.
local CMD = "opencode"
local TERM_OPTS = { win = { position = "right", width = 0.40, enter = false } }

local function terminal()
  return require("snacks.terminal")
end

return {
  "nickjvandyke/opencode.nvim",
  version = "*",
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
  end,
}
