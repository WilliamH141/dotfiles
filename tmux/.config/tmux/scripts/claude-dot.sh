#!/usr/bin/env bash
# claude dot: orange dot before the window name while @claude_done is set
# runs after the theme, which sets the window formats

dot='#{?@claude_done,#[fg=#ff9e64]● #[fg=#a9b1d6],}'

for opt in window-status-format window-status-current-format; do
  fmt=$(tmux show -gv "$opt")
  # already added (reload without the theme resetting it)
  case $fmt in *@claude_done*) continue ;; esac
  tmux set -g "$opt" "${fmt/\#W/${dot}#W}"
done
