#!/usr/bin/env bash
# claude dot: orange dot before the window name while @claude_done is set,
# and "● project" in the top bar when that's in another project
# runs after the theme, which sets the window formats and the top bar

dot='#{?@claude_done,#[fg=#ff9e64]● #[fg=#a9b1d6],}'

for opt in window-status-format window-status-current-format; do
  fmt=$(tmux show -gv "$opt")
  # already added (reload without the theme resetting it)
  case $fmt in *@claude_done*) continue ;; esac
  tmux set -g "$opt" "${fmt/\#W/${dot}#W}"
done

# every session (S) except this one, if any of its windows (W) has @claude_done.
# "scratch@api" shows as "api scratch"
others='#{S:#{?#{&&:#{!=:#{session_name},#{client_session}},#{m:*1*,#{W:#{@claude_done}}}},#[fg=#ff9e64]● #{s/^scratch@(.*)$/\1 scratch/:session_name}#[default]  ,}}'

right=$(tmux show -gv status-right)
case $right in
  *@claude_done*) ;;
  *) tmux set -g status-right "$others$right" ;;
esac
