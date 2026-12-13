#!/usr/bin/env bash
# only the popup may show a scratch session. if tmux puts a normal window in one
# (project closed, sessions restored, plain "tmux attach"), move it to a real project

# inside the popup the terminal is tmux itself, so its type starts with "tmux"
tmux list-clients -f '#{&&:#{m:scratch@*,#{client_session}},#{!:#{m:tmux*,#{client_termname}}}}' \
  -F '#{client_tty} #{client_session}' | while read -r client scratch; do
  # the project this scratch belongs to, or else the last used one
  project=$(~/.config/tmux/scripts/session-id.sh "${scratch#scratch@}")
  [ -n "$project" ] ||
    project=$(tmux list-sessions -f '#{!:#{m:scratch@*,#{session_name}}}' \
      -F '#{session_activity} #{session_id}' | sort -nr | head -1 | cut -d' ' -f2)
  [ -n "$project" ] && tmux switch-client -c "$client" -t "$project"
done
exit 0
