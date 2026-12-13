#!/usr/bin/env bash
# project picker (prefix o): list open sessions and zoxide folders, then go to the picked
# session, or open the picked folder
# not with "sesh connect": it names sessions only after the folder, so picking home/api while
# work/api is open would go to work/api. here it gets the parent folder in the name

# a line is "<icon> <session or folder>". esc cancels, and so does cmd+o again (it sends ctrl+a, then o)
# ESCDELAY: close on esc right away. fzf normally waits 100 ms in case it's the start of an arrow key
line=$(sesh list -t -z -H -d --icons | grep -v " scratch@" |
  ESCDELAY=10 fzf --ansi --no-sort --reverse --bind ctrl-a:abort --prompt "open> ") || exit 0

session_id() { ~/.config/tmux/scripts/session-id.sh "$1"; }

# is this session about $dir? (it can have started in a subfolder)
same_project() {
  local path
  path=$(tmux display -p -t "$1" '#{session_path}')
  path=$(cd "$path" 2>/dev/null && pwd -P)
  [[ "$path/" == "$dir/"* ]]
}

pick=${line#* }
case $pick in
  "~" | "~/"*) dir="$HOME${pick#"~"}" ;;
  /*) dir=$pick ;;
  *)
    id=$(session_id "$pick")
    [ -n "$id" ] && exec tmux switch-client -t "$id"
    exec sesh connect "$line"
    ;;
esac
dir=$(cd "$dir" 2>/dev/null && pwd -P) || exec sesh connect "$line"

# named after the git repo, plus the path inside it. no : or . in names: tmux uses them in
# targets, and tmux-resurrect doesn't bring back all the splits of "site.v2"
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=$dir
name="${root##*/}${dir#"$root"}"
name=${name//[:.]/_}
id=$(session_id "$name")

# the name is taken by another folder: put parent folders in front until it's free
parent=${root%/*}
while [ -n "$id" ] && ! same_project "$id" && [ -n "$parent" ]; do
  folder=${parent##*/}
  name="${folder//[:.]/_}/$name"
  parent=${parent%/*}
  id=$(session_id "$name")
done
[ -n "$id" ] || id=$(tmux new-session -d -P -F '#{session_id}' -s "$name" -c "$dir")
tmux switch-client -t "$id"
