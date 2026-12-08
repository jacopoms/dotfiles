-- Picks which AI CLI integration to load: claudecode.nvim or opencode.nvim.
-- Claude wins when both are installed; override with `NVIM_AI_CLI=opencode nvim`.
local function pick()
  local forced = vim.env.NVIM_AI_CLI
  if forced == "claude" or forced == "opencode" then
    return forced
  end
  if vim.fn.executable("claude") == 1 then
    return "claude"
  end
  if vim.fn.executable("opencode") == 1 then
    return "opencode"
  end
  return nil
end

return pick()
