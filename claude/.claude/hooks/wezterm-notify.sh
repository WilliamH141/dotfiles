#!/bin/bash
# claude code finished / needs input -> wezterm user var claude_status (osc 1337)
# in tmux: also sets @claude_done for the tmux dot, and wraps the code for passthrough
# hooks have no tty, so find the pane's tty
# usage: wezterm-notify.sh done|input

event="${1:-done}"

in_tmux=""
if [ -n "$TMUX_PANE" ] && command -v tmux >/dev/null 2>&1; then
  in_tmux=1
  # tmux dot, unless i'm looking at the window
  if [ "$event" = done ]; then
    seen=$(tmux display -p -t "$TMUX_PANE" '#{&&:#{window_active},#{session_attached}}' 2>/dev/null)
    [ "$seen" = 1 ] || tmux set -w -t "$TMUX_PANE" @claude_done 1 2>/dev/null
  fi
  id="tmux${TMUX_PANE#%}"
else
  [ -n "$WEZTERM_PANE" ] || exit 0   # not in wezterm
  id="$WEZTERM_PANE"
fi

# debounce: one signal per pane per 3s
stamp="${TMPDIR:-/tmp}/claude-wezterm-notify-$id"
now=$(date +%s)
last=$(cat "$stamp" 2>/dev/null || echo 0)
[ $((now - last)) -ge 3 ] || exit 0
echo "$now" > "$stamp"

tty=""
if [ -n "$in_tmux" ]; then
  # tmux pane's tty, tmux passes it on (only wezterm acts on it)
  # not $WEZTERM_PANE: tmux inherits it from whichever tab started the server
  tty=$(tmux display -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null)
else
  # ask wezterm for the pane's tty
  if command -v wezterm >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
    tty=$(wezterm cli list --format json 2>/dev/null |
      jq -r --argjson id "$WEZTERM_PANE" '.[] | select(.pane_id == $id) | .tty_name' 2>/dev/null)
  fi
  # fallback: walk up the process tree to a tty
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
fi
[ -n "$tty" ] && [ -w "$tty" ] || exit 0

# timestamp so every signal counts as a change
value=$(printf '%s:%s' "$event" "$(date +%s)" | base64 | tr -d '\n')
seq=$(printf '\033]1337;SetUserVar=claude_status=%s\007' "$value")
if [ -n "$in_tmux" ]; then   # passthrough: ESC P tmux; <code, ESCs doubled> ESC \
  seq=$(printf '\033Ptmux;%s\033\\' "${seq//$'\033'/$'\033\033'}")
fi
printf '%s' "$seq" > "$tty" 2>/dev/null
exit 0
