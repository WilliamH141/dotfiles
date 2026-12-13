#!/usr/bin/env bash
# prints the id ($3) of the session with exactly this name, nothing if there isn't one
# ids are safe as -t targets. names aren't: in "site.v2" tmux takes v2 for a pane
# usage: session-id.sh <name>

tmux list-sessions -F '#{session_id} #{session_name}' 2>/dev/null | while read -r id name; do
  # older tmux turns . into _
  if [ "$name" = "$1" ] || [ "$name" = "${1//./_}" ]; then
    echo "$id"
    break
  fi
done
