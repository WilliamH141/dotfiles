#!/bin/bash
# Tell WezTerm that Claude Code finished ("done") or needs input ("input").
# Sends a WezTerm user variable (OSC 1337 SetUserVar) named claude_status to
# the terminal pane Claude is running in. Hooks have no controlling terminal,
# so we look up the pane's tty instead of writing to /dev/tty.
# Usage: wezterm-notify.sh done|input

event="${1:-done}"
[ -n "$WEZTERM_PANE" ] || exit 0   # not running inside WezTerm

# Debounce: ignore repeat signals for this pane within 3 seconds.
stamp="${TMPDIR:-/tmp}/claude-wezterm-notify-$WEZTERM_PANE"
now=$(date +%s)
last=$(cat "$stamp" 2>/dev/null || echo 0)
[ $((now - last)) -ge 3 ] || exit 0
echo "$now" > "$stamp"

tty=""
# 1) Ask WezTerm which tty belongs to this pane.
if command -v wezterm >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
  tty=$(wezterm cli list --format json 2>/dev/null |
    jq -r --argjson id "$WEZTERM_PANE" '.[] | select(.pane_id == $id) | .tty_name' 2>/dev/null)
fi
# 2) Fallback: walk up the process tree until something has a tty.
if [ -z "$tty" ] || [ ! -w "$tty" ]; then
  tty=""
  pid=$$
  for _ in 1 2 3 4 5 6 7 8; do
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    [ -n "$pid" ] && [ "$pid" -gt 1 ] || break
    t=$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')
    if [ -n "$t" ] && [ "$t" != "??" ] && [ -w "/dev/$t" ]; then tty="/dev/$t"; break; fi
  done
fi
[ -n "$tty" ] && [ -w "$tty" ] || exit 0

# Value includes a timestamp so every signal counts as a change.
value=$(printf '%s:%s' "$event" "$(date +%s)" | base64 | tr -d '\n')
seq=$(printf '\033]1337;SetUserVar=claude_status=%s\007' "$value")
if [ -n "$TMUX" ]; then   # tmux needs a passthrough wrapper
  seq=$(printf '\033Ptmux;\033%s\033\\' "$seq")
fi
printf '%s' "$seq" > "$tty" 2>/dev/null
exit 0
