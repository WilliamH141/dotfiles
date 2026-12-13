#!/usr/bin/env bash
# scratch terminal for prefix t: attach to "scratch@<session>", create it if needed

# $TMUX is "socket,pid,session number". use that session: without -t, tmux guesses,
# and can pick another window's project
id="\$${TMUX##*,}"
session=$(tmux display -p -t "$id" '#{session_name}')

# same server as the popup, never a different tmux
socket=${TMUX%%,*}

# detach-on-destroy on: exit just closes the popup
# @project: lets rename-scratch.sh find this scratch
exec env -u TMUX tmux -S "$socket" new-session -A -s "scratch@$session" \; set-option detach-on-destroy on \; set-option @project "$id"
