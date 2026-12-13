#!/usr/bin/env bash
# a project's session closed: close its scratch session too
# usage: close-scratch.sh <closed session>

# closing a scratch disconnects whoever is in it, so move normal windows out first
~/.config/tmux/scripts/leave-scratch.sh
scratch=$(~/.config/tmux/scripts/session-id.sh "scratch@$1")
[ -n "$scratch" ] && tmux kill-session -t "$scratch"
exit 0
