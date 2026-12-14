#!/usr/bin/env bash
# Collects tmux-powerkit plugin values for the WezTerm status bar (powerkit.lua).
# Usage: powerkit-stats.sh <pane-cwd> <output-file> <plugin>...
# Writes one line per active plugin, in argument order:
#   name<TAB>health<TAB>icon<TAB>content
# Requires bash 4+ (powerkit uses associative arrays): run it with Homebrew bash.
# Reusing powerkit's own collectors keeps the numbers identical to tmux.
set -uo pipefail

cwd="$1"
out="$2"
shift 2

# WezTerm launched from the Dock has a bare launchd environment: no Homebrew on
# PATH (kubectl, git, gh) and no KUBECONFIG. Rebuild them like the shell does.
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:$PATH"
if [[ -z "${KUBECONFIG:-}" ]]; then
	kubeconfigs=("$HOME"/.kube/*.config "$HOME/.kube/config")
	KUBECONFIG=$(IFS=:; printf '%s' "${kubeconfigs[*]}")
	export KUBECONFIG
fi

POWERKIT_ROOT="${POWERKIT_ROOT:-$HOME/.tmux/plugins/tmux-powerkit}"
export POWERKIT_ROOT
[[ -f "$POWERKIT_ROOT/src/core/bootstrap.sh" ]] || exit 1

tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpdir"' EXIT

# kubernetes: read context/namespace from kubeconfig only. Powerkit's plugin also
# probes the cluster, which goes through aws-vault auth and would hide the
# segment (or prompt) when run in the background from WezTerm.
collect_kubernetes() {
	command -v kubectl >/dev/null || return 0
	local context namespace health="ok" keyword
	context=$(kubectl config current-context 2>/dev/null) || return 0
	[[ -n "$context" ]] || return 0
	namespace=$(kubectl config view --minify -o 'jsonpath={..namespace}' 2>/dev/null)
	for keyword in prod production; do
		[[ "${context,,}" == *"$keyword"* ]] && health="error"
	done
	printf 'kubernetes\t%s\t%s\t%s\n' "$health" $'\U000F10FE' "${context}${namespace:+/$namespace}"
}

collect() {
	local name="$1"
	if [[ "$name" == "kubernetes" ]]; then
		collect_kubernetes >"$tmpdir/$name" 2>/dev/null
		return
	fi
	(
		# Powerkit's git plugin asks tmux for the pane path; answer with the
		# WezTerm pane's cwd instead. Every other tmux call goes to the real tmux.
		tmux() {
			if [[ "$*" == *"#{pane_current_path}"* ]]; then
				printf '%s\n' "$cwd"
			else
				command tmux "$@"
			fi
		}
		cd "$cwd" 2>/dev/null || cd "$HOME" || exit 0
		. "$POWERKIT_ROOT/src/core/bootstrap.sh"
		. "$POWERKIT_ROOT/src/plugins/$name.sh" || exit 0
		_set_plugin_context "$name"
		if declare -F plugin_check_dependencies >/dev/null; then
			plugin_check_dependencies || exit 0
		fi
		declare -F plugin_declare_options >/dev/null && plugin_declare_options
		plugin_data_clear
		plugin_collect || exit 0
		[[ "$(plugin_get_state)" == "active" ]] || exit 0
		local content health="ok" icon=""
		content=$(plugin_render)
		[[ -n "$content" ]] || exit 0
		declare -F plugin_get_health >/dev/null && health=$(plugin_get_health)
		declare -F plugin_get_icon >/dev/null && icon=$(plugin_get_icon)
		printf '%s\t%s\t%s\t%s\n' "$name" "$health" "$icon" "${content//$'\n'/ }"
	) >"$tmpdir/$name" 2>/dev/null
}

# Plugins are slow (cpu/kubernetes take ~1s), so run them in parallel.
for name in "$@"; do
	[[ "$name" =~ ^[a-z0-9_-]+$ ]] && collect "$name" &
done
wait

# Assemble in the requested order and replace the output atomically.
for name in "$@"; do
	[[ -f "$tmpdir/$name" ]] && cat "$tmpdir/$name"
done >"$tmpdir/all"
mv -f "$tmpdir/all" "$out"
