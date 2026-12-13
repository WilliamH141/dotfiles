#!/usr/bin/env bash
# ghostty runs this: open the last used session that isn't open in another window, or make a new one
# (two windows on the same session would show and type the same thing). skips scratch sessions

session=$(tmux list-sessions -f '#{&&:#{!:#{session_attached}},#{!:#{m:scratch@*,#{session_name}}}}' \
  -F '#{session_activity} #{session_id}' 2>/dev/null | sort -nr | head -1 | cut -d' ' -f2)
[ -n "$session" ] && exec tmux attach -t "$session"

# main, or main-2, main-3... if that's taken
name=main
n=2
while [ -n "$(~/.config/tmux/scripts/session-id.sh "$name")" ]; do
  name="main-$n"
  n=$((n + 1))
done
exec tmux new-session -s "$name"
