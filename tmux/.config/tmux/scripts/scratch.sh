#!/usr/bin/env bash
# scratch terminal for prefix t: attach to "scratch-<session>", create it if needed

# popups don't fill in #{...}, so look the session up here
session=$(tmux display -p '#{session_name}')

# same server as the popup, never a different tmux
socket=${TMUX%%,*}

# detach-on-destroy on: exit just closes the popup
exec env -u TMUX tmux -S "$socket" new-session -A -s "scratch-$session" \; set-option detach-on-destroy on
