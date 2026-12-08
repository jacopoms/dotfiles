# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles for a macOS terminal-centric development setup. There is no build or test suite — "running" a change means sourcing/reloading the relevant program's config. Files live in the repo and are **symlinked** into `$HOME` and `$HOME/.config` by `install.sh`.

## Installation model (critical to understand before editing)

`install.sh` is the source of truth for how files map to their live locations:

- Home dotfiles are symlinked as `~/.<name>` — e.g. `zshrc` → `~/.zshrc`, `gitconfig` → `~/.gitconfig`, `myjan.omp.json` → `~/.myjan.omp.json`. Note the repo files have **no leading dot**; the dot is added at the symlink.
- `.config` directories (`nvim`, `wezterm`, `bat`, `ghostty`) are symlinked as `~/.config/<name>`.
- `starship.toml` → `~/.config/starship.toml`.

Because everything is symlinked, editing a file in this repo immediately affects the live environment. To apply changes: `source ~/.zshrc` (shell), reload tmux with `<prefix> r` / `tmux source ~/.tmux.conf`, or restart the terminal emulator. Neovim picks up Lua changes on restart.

`install.sh` uses plain `ln -s` and does **not** remove existing files first — it is not idempotent. Adding a new dotfile means adding it to the `dotfiles` or `config_dirs` array in `install.sh`.

## Common commands

- Install missing tools + create symlinks: `./install.sh` (uses Homebrew or MacPorts)
- Update zsh plugins: `antidote update` (plugins declared in `zsh_plugins.txt`)
- Format Lua: `stylua nvim/` (config in `nvim/stylua.toml` — 2 spaces, 120 col)
- Neovim plugin lockfile is `nvim/lazy-lock.json`; update via `:Lazy update` inside nvim.

## Layout

- Shell: `zshrc`, `bashrc`, `bash_aliases`, `zsh_plugins.txt` (antidote plugin list)
- Prompt: `myjan.omp.json` (Oh My Posh, the active prompt) and `starship.toml` (alternate). The README/oh-my-posh theme detects language versions from `.tool-versions`/`.ruby-version`/etc.
- Git: `gitconfig` (editor = nvim, pager = delta), `gitignore_global`
- Terminals: `ghostty/`, `wezterm/`
- Multiplexer: `tmux.conf` (uses TPM, installed to `~/.tmux/plugins/tpm`)
- `bat/`: bat pager config
- `tool-versions`: asdf/mise runtime versions (symlinked as `~/.tool-versions`)
- `nvim/`: see below

## Neovim configuration

LazyVim-based, Lua, managed by lazy.nvim. Structure:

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

### Keymap conflicts

LazyVim ships many default keymaps. Before adding or changing any keymap, audit for conflicts across: `lua/config/keymaps.lua`, per-plugin `keys = {}` specs in `lua/plugins/`, and the LazyVim defaults under `~/.local/share/nvim/lazy/LazyVim/` (including keymaps added by the extras listed in `lazyvim.json`). `AGENTS.md` documents the full audit checklist and the already-claimed `<leader>g*` git slots.

## Conventions

- Lua: `snake_case` for locals/functions, `PascalCase` for modules, `UPPERCASE` for constants, `_` prefix for private. Prefer modern Neovim API (`vim.keymap.set`, `vim.opt`, `vim.notify`) over Vimscript/deprecated calls. Lazy-load plugins via events/commands/filetypes.
- Keep changes minimal and surgical; these are working configs, not a greenfield project.

## Note

`AGENTS.md` contains a longer, role-oriented version of this guidance (shell, terminal, nvim, git, tool-version, and install-script "agents"). It is the authoritative source for the detailed Neovim keymap-audit procedure; keep the two roughly in sync when changing conventions.
