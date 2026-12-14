-- Retro tab bar styled after tmux-powerkit (fabioluciano/tmux-powerkit) with:
--   @powerkit_window_index_style "box", @powerkit_window_index_icons "true",
--   @powerkit_edge_separator_style "rounded:all".
-- Left: rounded "session" pill (workspace). Then the tabs, each drawn as
-- [index box | icon + title] joined by powerline arrows, capped with rounded edges.
-- Palettes mirror powerkit's dracula/dark and catppuccin/latte themes, and the
-- -lighter/-darkest shades use powerkit's own math so colors match tmux exactly.
local wezterm = require("wezterm") --[[@as Wezterm]]

local M = {}

local GLYPH = {
	left_cap = utf8.char(0xe0b6), -- rounded left edge
	right_cap = utf8.char(0xe0b4), -- rounded right edge
	arrow_left = utf8.char(0xe0b2), -- solid left-pointing powerline arrow
	session = utf8.char(0xf302), -- apple
	copy = utf8.char(0xf11c), -- keyboard (powerkit's prefix icon)
	zoom = utf8.char(0xf531),
	default_icon = utf8.char(0xf489), -- terminal
}

-- powerkit "box" index icons (nf-md-numeric_N_box_outline); not evenly spaced.
local INDEX_GLYPHS = { 0xf03a1, 0xf03a4, 0xf03a7, 0xf03aa, 0xf03ad, 0xf03b1, 0xf03b3, 0xf03b6, 0xf03b9, 0xf03bc }

-- Subset of powerkit's process -> icon map.
local PROCESS_ICONS = {
	nvim = 0xe7c5,
	vim = 0xe7c5,
	vi = 0xe7c5,
	zsh = 0xf489,
	bash = 0xf489,
	fish = 0xf489,
	sh = 0xf489,
	ssh = 0xf489,
	claude = 0xf06a9,
	opencode = 0xf06a9,
	codex = 0xf06a9,
	git = 0xf1d3,
	lazygit = 0xf1d3,
	tig = 0xf1d3,
	gh = 0xf09b,
	ruby = 0xe739,
	irb = 0xe739,
	rails = 0xe739,
	bundle = 0xe739,
	node = 0xe718,
	yarn = 0xe718,
	pnpm = 0xe718,
	npm = 0xe71e,
	npx = 0xe71e,
	python = 0xe73c,
	python3 = 0xe73c,
	uv = 0xe73c,
	docker = 0xf308,
	kubectl = 0xf10fe,
	k9s = 0xf10fe,
	helm = 0xf10fe,
	psql = 0xe76e,
	go = 0xe627,
	cargo = 0xe7a8,
	htop = 0xf04c5,
	btop = 0xf04c5,
	top = 0xf04c5,
	tmux = 0xebc8,
	yazi = 0xf07b,
	less = 0xf02d,
	man = 0xf02d,
	bat = 0xf02d,
	curl = 0xf0ac,
	make = 0xf425,
	terraform = 0xf1bb,
}

local PALETTES = {
	dark = { -- powerkit dracula/dark
		statusbar_bg = "#44475a",
		session_bg = "#bd93f9",
		session_fg = "#282a36",
		session_copy_bg = "#8be9fd",
		session_search_bg = "#f1fa8c",
		active = "#ff79c6",
		inactive = "#6272a4",
		health = { ok = "#3a3d4e", good = "#50fa7b", info = "#8be9fd", warning = "#f1fa8c", error = "#ff5555" },
	},
	light = { -- powerkit catppuccin/latte
		statusbar_bg = "#ccd0da",
		session_bg = "#8839ef",
		session_fg = "#eff1f5",
		session_copy_bg = "#209fb5",
		session_search_bg = "#df8e1d",
		active = "#ea76cb",
		inactive = "#bcc0cc",
		health = { ok = "#6c6f85", good = "#40a02b", info = "#1e66f5", warning = "#df8e1d", error = "#d20f39" },
	},
}

local function hex_to_rgb(hex)
	return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

-- powerkit -lighter (20%): move each channel toward white.
local function lighter(hex)
	local r, g, b = hex_to_rgb(hex)
	local f = function(c)
		return math.min(255, c + (255 - c) * 200 // 1000)
	end
	return string.format("#%02x%02x%02x", f(r), f(g), f(b))
end

-- powerkit -darkest (55%): scale each channel down.
local function darkest(hex)
	local r, g, b = hex_to_rgb(hex)
	local f = function(c)
		return c * 445 // 1000 -- matches powerkit output (#bcc0cc -> #53555a)
	end
	return string.format("#%02x%02x%02x", f(r), f(g), f(b))
end

-- powerkit -lightest (80%).
local function lightest(hex)
	local r, g, b = hex_to_rgb(hex)
	local f = function(c)
		return math.min(255, c + (255 - c) * 800 // 1000)
	end
	return string.format("#%02x%02x%02x", f(r), f(g), f(b))
end

-- Readable text on `bg`, picked the way powerkit renders plugin segments:
-- light background -> darkest shade of `base`, dark background -> lightest shade.
local function contrast_fg(bg, base)
	local r, g, b = hex_to_rgb(bg)
	local brightness = 0.299 * r + 0.587 * g + 0.114 * b
	return brightness >= 128 and darkest(base) or lightest(base)
end

--- Append one powerkit segment, [edge][ icon box ][arrow][ content ], to `items`.
---@param items table FormatItems being built
---@param s table { base, edge_bg, edge, box_text, box_fg, fg, text, bold }
local function push_segment(items, s)
	local box = lighter(s.base)
	local weight = s.bold and "Bold" or "Normal"
	local list = {
		{ Background = { Color = s.edge_bg } },
		{ Foreground = { Color = box } },
		{ Text = s.edge },
		{ Background = { Color = box } },
		{ Foreground = { Color = s.box_fg } },
		{ Attribute = { Intensity = weight } },
		{ Text = s.box_text },
		{ Foreground = { Color = s.base } },
		{ Text = GLYPH.arrow_left },
		{ Background = { Color = s.base } },
		{ Foreground = { Color = s.fg } },
		{ Text = s.text },
		{ Attribute = { Intensity = "Normal" } },
	}
	for _, item in ipairs(list) do
		items[#items + 1] = item
	end
end

local function push_right_cap(items, bar_bg, base)
	items[#items + 1] = { Background = { Color = bar_bg } }
	items[#items + 1] = { Foreground = { Color = base } }
	items[#items + 1] = { Text = GLYPH.right_cap }
end

local function basename(s)
	return (s or ""):gsub("(.*[/\\])(.*)", "%2")
end

local function index_glyph(n)
	local out = {}
	for digit in tostring(n):gmatch("%d") do
		out[#out + 1] = utf8.char(INDEX_GLYPHS[tonumber(digit) + 1])
	end
	return table.concat(out)
end

local function tab_title(tab)
	if tab.tab_title and #tab.tab_title > 0 then
		return tab.tab_title
	end
	local process = basename(tab.active_pane.foreground_process_name)
	if process ~= "" then
		return process
	end
	return tab.active_pane.title
end

local function tab_icon(tab)
	if tab.active_pane.is_zoomed then
		return GLYPH.zoom
	end
	local code = PROCESS_ICONS[basename(tab.active_pane.foreground_process_name)]
	return code and utf8.char(code) or GLYPH.default_icon
end

-- ---------------------------------------------------------------------------
-- Stats (right status): powerkit's own plugin collectors, run by
-- powerkit-stats.sh in the background so the GUI never waits on them.
-- ---------------------------------------------------------------------------

-- Same order as the tmux status bar (@powerkit_plugins).
local STATS_PLUGINS = { "kubernetes", "git", "cpu", "memory", "gpu", "netspeed" }
local STATS_REFRESH_SECONDS = 5
local STATS_SCRIPT = wezterm.config_dir .. "/powerkit-stats.sh"
local STATS_FILE = (os.getenv("TMPDIR") or "/tmp/") .. "wezterm-powerkit-stats"

-- powerkit needs bash 4+; macOS /bin/bash is 3.2.
local function find_bash()
	for _, path in ipairs({ "/opt/homebrew/bin/bash", "/usr/local/bin/bash" }) do
		local f = io.open(path, "r")
		if f then
			f:close()
			return path
		end
	end
end
local BASH = find_bash()

local stats_state = { last_refresh = 0, last_cwd = nil }

local function pane_cwd(pane)
	local ok, cwd = pcall(function()
		return pane:get_current_working_dir()
	end)
	if not ok or not cwd then
		return wezterm.home_dir
	end
	if type(cwd) == "userdata" or type(cwd) == "table" then
		return cwd.file_path or wezterm.home_dir
	end
	return (tostring(cwd):gsub("^file://[^/]*", "")) -- older wezterm: URL string
end

-- Kick off a background refresh when stale or when the focused pane changed dir.
local function maybe_refresh_stats(window, pane)
	if not BASH or not window:is_focused() then
		return
	end
	local now = os.time()
	local cwd = pane_cwd(pane)
	local stale = now - stats_state.last_refresh >= STATS_REFRESH_SECONDS
	local moved = cwd ~= stats_state.last_cwd and now > stats_state.last_refresh
	if not (stale or moved) then
		return
	end
	stats_state.last_refresh, stats_state.last_cwd = now, cwd
	local args = { BASH, STATS_SCRIPT, cwd, STATS_FILE }
	for _, name in ipairs(STATS_PLUGINS) do
		args[#args + 1] = name
	end
	wezterm.background_child_process(args)
end

--- Last collected stats: list of { name, health, icon, text }.
local function read_stats()
	local f = io.open(STATS_FILE, "r")
	if not f then
		return {}
	end
	local stats = {}
	for line in f:lines() do
		local name, health, icon, text = line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
		if name then
			stats[#stats + 1] = { name = name, health = health, icon = icon, text = text:match("^%s*(.-)%s*$") }
		end
	end
	f:close()
	return stats
end

--- Style the tab bar like tmux-powerkit.
---@param config table wezterm config builder/table
---@param scheme string active color scheme name (light palette when it is "Catppuccin Latte")
function M.setup(config, scheme)
	local p = PALETTES[(scheme or ""):find("Latte") and "light" or "dark"]

	config.use_fancy_tab_bar = false -- one row in the terminal font: compact height
	config.show_new_tab_button_in_tab_bar = false
	config.tab_max_width = 40
	config.colors = config.colors or {}
	config.colors.tab_bar = { background = p.statusbar_bg }
	config.status_update_interval = 2000

	local function base_of(tab)
		return tab.is_active and p.active or p.inactive
	end

	wezterm.on("format-tab-title", function(tab, tabs, _, _, _, max_width)
		local base = base_of(tab)
		local is_first = tab.tab_index == 0
		local is_last = tab.tab_index == #tabs - 1

		local index = " " .. index_glyph(tab.tab_index + 1) .. " "
		-- edge + index + arrow + " icon " + title + " " + optional right cap
		local fixed = 1 + wezterm.column_width(index) + 1 + 3 + 1 + (is_last and 1 or 0)
		local title = wezterm.truncate_right(tab_title(tab), math.max(1, max_width - fixed))

		local items = {}
		push_segment(items, {
			base = base,
			-- Opening edge: rounded cap on the bar for the first tab, otherwise an
			-- arrow over the previous tab's body (tabs is 1-based, tab_index 0-based).
			edge_bg = is_first and p.statusbar_bg or base_of(tabs[tab.tab_index]),
			edge = is_first and GLYPH.left_cap or GLYPH.arrow_left,
			box_text = index,
			box_fg = darkest(base), -- tmux windows always use -darkest text
			fg = darkest(base),
			text = " " .. tab_icon(tab) .. " " .. title .. " ",
			bold = tab.is_active,
		})
		if is_last then
			push_right_cap(items, p.statusbar_bg, base)
		end
		return items
	end)

	local function render_stats()
		local items, prev_base = {}, nil
		for _, stat in ipairs(read_stats()) do
			local base = p.health[stat.health] or p.health.ok
			push_segment(items, {
				base = base,
				edge_bg = prev_base or p.statusbar_bg,
				edge = prev_base and GLYPH.arrow_left or GLYPH.left_cap,
				box_text = stat.icon .. " ",
				box_fg = contrast_fg(lighter(base), base),
				fg = contrast_fg(base, base),
				text = " " .. stat.text .. " ",
				bold = stat.health ~= "ok", -- powerkit emphasises non-ok states
			})
			prev_base = base
		end
		if prev_base then
			push_right_cap(items, p.statusbar_bg, prev_base)
		end
		return wezterm.format(items)
	end

	wezterm.on("update-status", function(window, pane)
		maybe_refresh_stats(window, pane)
		window:set_right_status(render_stats())

		-- Session pill: workspace name; recolored in copy/search mode like powerkit.
		local key_table = window:active_key_table()
		local bg, icon = p.session_bg, GLYPH.session
		if key_table == "copy_mode" then
			bg, icon = p.session_copy_bg, GLYPH.copy
		elseif key_table == "search_mode" then
			bg, icon = p.session_search_bg, GLYPH.copy
		end
		window:set_left_status(wezterm.format({
			{ Background = { Color = p.statusbar_bg } },
			{ Foreground = { Color = bg } },
			{ Text = GLYPH.left_cap },
			{ Background = { Color = bg } },
			{ Foreground = { Color = p.session_fg } },
			---@diagnostic disable-next-line: missing-fields (wezterm-types wrongly requires Underline)
			{ Attribute = { Intensity = "Bold" } },
			{ Text = " " .. icon .. " " .. window:active_workspace() .. " " },
			---@diagnostic disable-next-line: missing-fields (wezterm-types wrongly requires Underline)
			{ Attribute = { Intensity = "Normal" } },
			{ Background = { Color = p.statusbar_bg } },
			{ Foreground = { Color = bg } },
			{ Text = GLYPH.right_cap .. " " },
		}))
	end)
end

return M
