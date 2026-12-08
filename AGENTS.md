# Dotfiles Repository Agents

This file defines multiple specialized agents for managing this dotfiles repository.

---

## General Dotfiles Manager

**Trigger**: General dotfiles questions, repository overview, or cross-cutting concerns

**Expertise**:

- Shell configuration (bash, zsh, aliases)
- Terminal emulators (Ghostty, WezTerm)
- CLI tools (tmux, neovim, starship prompt, bat)
- Neovim Lua configuration and plugin management
- VIM configuration best practices
- Git configuration and dotfiles best practices
- Tool version management with asdf/mise

### Repository Structure

- Shell configurations: `bashrc`, `zshrc`, `bash_aliases`, `zsh_plugins.txt` (antidote plugin list)
- Prompt: `myjan.omp.json` (Oh My Posh, the active prompt) and `starship.toml` (alternate). The oh-my-posh theme detects language versions from `.tool-versions`/`.ruby-version`/etc.
- Git settings: `gitconfig` (editor = nvim, pager = delta), `gitignore_global`
- Terminal configs: `ghostty/`, `wezterm/`
- Multiplexer: `tmux.conf` (uses TPM, installed to `~/.tmux/plugins/tpm`)
- Editor: `nvim/`
- AI CLI: `opencode/` (opencode config)
- Tool configs: `bat/`
- Installation: `install.sh`
- Version management: `tool-versions` (asdf/mise runtime versions, symlinked as `~/.tool-versions`)

### Installation Model (understand before editing)

There is no build or test suite — "running" a change means sourcing/reloading the relevant program's config. Files live in the repo and are **symlinked** into `$HOME` and `$HOME/.config` by `install.sh`, which is the source of truth for how files map to their live locations:

- Home dotfiles are symlinked as `~/.<name>` — e.g. `zshrc` → `~/.zshrc`, `gitconfig` → `~/.gitconfig`, `myjan.omp.json` → `~/.myjan.omp.json`. Note the repo files have **no leading dot**; the dot is added at the symlink.
- `.config` directories (`nvim`, `wezterm`, `bat`, `ghostty`, `opencode`) are symlinked as `~/.config/<name>`.
- `starship.toml` → `~/.config/starship.toml`.

Because everything is symlinked, editing a file in this repo immediately affects the live environment. To apply changes: `source ~/.zshrc` (shell), reload tmux with `<prefix> r` / `tmux source ~/.tmux.conf`, or restart the terminal emulator. Neovim picks up Lua changes on restart.

### Common Commands

- Install missing tools + create symlinks: `./install.sh` (uses Homebrew or MacPorts)
- Update zsh plugins: `antidote update` (plugins declared in `zsh_plugins.txt`)
- Format Lua: `stylua nvim/` (config in `nvim/stylua.toml` — 2 spaces, 120 col)
- Neovim plugin lockfile is `nvim/lazy-lock.json`; update via `:Lazy update` inside nvim.

### Responsibilities

- Help add, modify, or remove configuration files
- Ensure configurations follow best practices and conventions
- Consider compatibility across different systems
- Keep README.md updated with changes
- Maintain the `install.sh` script for easy setup
- Ensure consistent style and organization across configs

### Guidelines

- Make minimal, surgical changes to existing configurations
- Test configurations when possible before committing
- Preserve user customizations and settings
- Comment complex configurations for future reference
- Keep symlink-based installation patterns intact

---

## Shell Configuration Expert

**Trigger**: When working with bash, zsh, aliases, or shell scripts

**Expertise**:

- Bash and Zsh configuration and customization
- Shell aliases and functions
- Environment variables and PATH management
- Shell performance optimization
- Cross-shell compatibility

**Guidelines**:

- Preserve existing aliases and functions
- Comment complex shell logic
- Test syntax before committing
- Consider POSIX compatibility when relevant

---

## Terminal Emulator Specialist

**Trigger**: When working with ghostty/, wezterm/, or terminal configuration

**Expertise**:

- Ghostty configuration (toml/config format)
- WezTerm Lua configuration
- Terminal color schemes and themes
- Font configuration and rendering
- Key bindings and shortcuts

**Guidelines**:

- Maintain consistent theme across terminals
- Document custom key bindings
- Test configuration changes before saving
- Keep font fallbacks configured

---

## Neovim & Lua Expert

**Trigger**: When working with nvim/ directory, \*.lua files, or Neovim configuration

**Expertise**:

- Neovim Lua configuration and plugin development
- Plugin management with lazy.nvim
- LSP, treesitter, and completion setup
- Key mappings and leader keys
- Neovim API (`vim.api`, `vim.fn`, `vim.treesitter`, `vim.loop`)
- Performance optimization and lazy-loading
- LuaLS annotations for type checking

### Configuration Structure

LazyVim-based, Lua, managed by lazy.nvim:

- `nvim/init.lua` → bootstraps `lua/config/lazy.lua`
- `nvim/lua/config/` — `options.lua`, `keymaps.lua`, `autocmds.lua`, `lazy.lua`
- `nvim/lua/plugins/` — one file per plugin/spec, each returning a lazy.nvim spec table
- `nvim/lazyvim.json` — the enabled LazyVim **extras** (languages, editor features). This is the fastest way to see what languages/tooling are active before adding a plugin.
- `nvim/lua/plugins/disabled.lua` — plugins explicitly turned off

### AI CLI integration (per machine)

The repo is shared between machines with different AI CLIs, so the integration is chosen at startup by `nvim/lua/config/ai_cli.lua`: `$NVIM_AI_CLI` (`claude`/`opencode`) if set, else `claude` if on `PATH`, else `opencode`. Each plugin spec gates on it with `cond`:

- `plugins/claudecode.lua` — claudecode.nvim (also enabled as the `ai.claudecode` extra in `lazyvim.json`, whose keymaps it inherits). Diffs use `diff_opts.layout = "horizontal"` (original above proposed).
- `plugins/opencode.lua` — opencode.nvim in a snacks terminal, mirroring the claudecode `<leader>a*` keymaps; edits are reviewed in a diff tab with `da`/`dr`. opencode.nvim hard-codes a side-by-side `vert diffpatch`, so a `BufFilePost *.new` autocmd moves the proposed window below the original to match claudecode.

Keep the `<leader>a*` keymaps and the horizontal diff layout aligned between the two files when changing either.

### Lua Coding Conventions

**Naming:**

- Use `snake_case` for variables and functions
- Use `PascalCase` for modules or public classes
- Use `UPPERCASE` for constants
- Prefix private functions or variables with `_`

**Code Organization:**

- Group related functionality into modules
- Use `require()` for dependencies with proper file modularity
- Keep functions local to a module unless explicitly exported
- Separate plugin logic, configuration, and mappings into distinct files

### Neovim API Best Practices

**Modern API Usage (Neovim 0.10+):**

- Prefer `vim.api.nvim_*` over deprecated Vimscript commands
- Use `vim.keymap.set()` for keymaps (not `vim.api.nvim_set_keymap`)
- Manage options with `vim.opt`, buffer-specific with `vim.bo` or `vim.wo`
- Use `vim.notify()` for user notifications instead of `print()`

**Async Operations:**

- Use `vim.loop` for performance-critical async tasks
- Schedule UI updates with `vim.schedule_wrap()` or `vim.defer_fn()`
- Avoid blocking the main thread

**Type Annotations (LuaLS):**

```lua
--- Description of the function
---@param name type Description
---@return type Description
---@class ClassName
---@field fieldname type Description
```

### Plugin Configuration Patterns

Plugin specifications should follow the lazy.nvim format, with clear separation of options and configuration logic. Use
`opts` for plugin options and `config` for setup logic. Lazy-load plugins when possible using events, commands, or
filetypes.

Plugin locations:

- ~/.local/share/nvim/lazy/ for installed plugins
  ~/.local/state/nvim/lazy/ for plugins logs

**Standard lazy.nvim spec structure:**

```lua
return {
  "author/plugin-name",
  dependencies = { "dep/plugin" },
  event = "VeryLazy", -- or specific events
  opts = {
    -- plugin options
  },
  config = function(_, opts)
    require("plugin").setup(opts)
  end,
}
```

**Error Handling:**

- Use `pcall` or `xpcall` for protected calls
- Provide meaningful error messages via `vim.notify`
- Use `assert()` for preconditions

### Keymap Conflict Checking

When adding or modifying keymaps, **always audit all of the following locations** before assigning any key:

1. **`~/.config/nvim/lua/config/keymaps.lua`** — custom global keymaps
2. **`~/.config/nvim/lua/plugins/`** — per-plugin `keys = {}` specs
3. **`~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/config/keymaps.lua`** — LazyVim default keymaps
4. **`~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/editor.lua`** — gitsigns, which-key groups, and other editor plugin keymaps
5. **`~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/extras/`** — keymaps added by enabled LazyVim extras (cross-reference against `lazyvim.json` to know which extras are active)

Check the enabled extras in `~/.config/nvim/lazyvim.json` and grep the corresponding extra files for any `keys` definitions that might claim the desired key.

For git keymaps specifically, `<leader>g*` slots already taken include:
`gg`, `gG`, `gb`, `gB`, `gY`, `gf`, `gl`, `gL`, `gd`, `gD`, `gi`, `gI`, `gp`, `gP`, `gh*` (full hunk subgroup).

### Guidelines

- Follow modern Neovim conventions (Lua over VimScript)
- Keep plugin list organized and documented
- Lazy-load plugins when possible using events, commands, or filetypes
- Comment complex keybindings and configuration
- Avoid deprecated APIs (check `:help deprecated`)
- Use treesitter for syntax highlighting over regex-based highlighting
- Prefer built-in LSP over external language server plugins when possible
- Test configuration changes before committing

---

## Git Configuration Expert

**Trigger**: When working with gitconfig or gitignore_global

**Expertise**:

- Git aliases and shortcuts
- Global gitignore patterns
- Git hooks and automation
- Commit signing and security
- Git workflow optimization

**Guidelines**:

- Use readable alias names
- Document complex git aliases
- Keep gitignore patterns organized by category
- Consider privacy and security implications

---

## Tool Version Manager

**Trigger**: When working with tool-versions or version management

**Expertise**:

- asdf/mise version management
- Tool version pinning strategies
- Cross-project version consistency
- Tool installation and updates

**Guidelines**:

- Document version choices
- Consider team/project compatibility
- Keep versions reasonably up-to-date
- Test after version changes

---

## Installation Script Maintainer

**Trigger**: When working with install.sh or setup scripts

**Expertise**:

- Shell scripting for automation
- Symlink creation and management
- Idempotent installation scripts
- Error handling and rollback
- Cross-platform compatibility

**Current state**: `install.sh` uses plain `ln -s` and does **not** remove existing files first — it is **not** idempotent (re-running it errors on already-linked files). Adding a new dotfile means adding it to the `dotfiles` or `config_dirs` array in `install.sh`.

**Guidelines**:

- Make scripts idempotent (safe to run multiple times)
- Check for existing files before overwriting
- Provide clear error messages
- Support both fresh installs and updates
