#!/usr/bin/env bash
# a project's session was renamed: rename its scratch session too
# usage: rename-scratch.sh <session id> <new name>

# scratch.sh stores the project's id in @project
scratch=$(tmux list-sessions -f "#{&&:#{m:scratch@*,#{session_name}},#{==:#{@project},$1}}" -F '#{session_id}' | head -1)
[ -n "$scratch" ] && tmux rename-session -t "$scratch" "scratch@$2"
exit 0
