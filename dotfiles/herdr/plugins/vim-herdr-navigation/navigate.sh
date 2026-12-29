#!/usr/bin/env bash
#
# vim-herdr-navigation — herdr side
#
# Invoked by a herdr keybind as: navigate.sh <left|down|up|right>
#
# If the focused pane is running Vim/Neovim in the foreground, hand the matching
# Ctrl chord to that pane so Vim moves between its own splits (and, at a split
# edge, calls back into herdr to cross the pane boundary). The same
# forwarding can be turned on for other TUIs that own Ctrl+h/j/k/l themselves via
# HERDR_NAV_PASSTHROUGH_RE (off by default — see below). For any other foreground
# process, move herdr's pane focus directly.
#
# Requires Node.js to read herdr's JSON response. If it is unavailable, the
# bindings still move herdr pane focus.

set -euo pipefail

dir="${1:?usage: navigate.sh <left|down|up|right>}"
herdr="${HERDR_BIN_PATH:-herdr}"
pane="${HERDR_PANE_ID:-}"

case "$dir" in
  left)  key="ctrl+h" ;;
  down)  key="ctrl+j" ;;
  up)    key="ctrl+k" ;;
  right) key="ctrl+l" ;;
  *) echo "navigate.sh: unknown direction: $dir" >&2; exit 2 ;;
esac

# Foreground process names that mean "Vim is in control of this pane".
# Same matcher vim-tmux-navigator uses: vi, vim, nvim, view, gvim, *diff, ...
vim_re='^g?(view|l?n?vim?x?)(diff)?$'

# Opt-in passthrough for non-Vim TUIs: HERDR_NAV_PASSTHROUGH_RE is an
# ERE matched against the lower-cased process name. Empty (default) forwards only Vim.
passthrough_re="${HERDR_NAV_PASSTHROUGH_RE:-}"

if [ -n "$pane" ] && command -v node >/dev/null 2>&1; then
  while IFS= read -r -d '' name; do
    if [[ $name =~ $vim_re || ( -n $passthrough_re && $name =~ $passthrough_re ) ]]; then
      exec "$herdr" pane send-keys "$pane" "$key"
    fi
  done < <(
    "$herdr" pane process-info --pane "$pane" 2>/dev/null | node -e '
      const response = JSON.parse(require("node:fs").readFileSync(0, "utf8"));
      for (const { name } of response.result?.process_info?.foreground_processes ?? []) {
        process.stdout.write(name.toLowerCase() + "\0");
      }
    ' 2>/dev/null
  )
fi

exec "$herdr" pane focus --direction "$dir" --current
