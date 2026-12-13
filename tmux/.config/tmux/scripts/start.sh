#!/usr/bin/env bash
# ghostty runs this: open the last used session, or make "main" if there isn't one
# skips scratch sessions, and prefers one that isn't open in another window

session=$(tmux list-sessions -f '#{!:#{m:scratch-*,#{session_name}}}' \
  -F '#{?session_attached,0,1} #{session_activity} #{session_name}' 2>/dev/null |
  sort -k1,1nr -k2,2nr | head -1 | cut -d' ' -f3-)

[ -n "$session" ] && exec tmux attach -t "=$session"
exec tmux new-session -s main
