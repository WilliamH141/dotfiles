#!/bin/bash
# Bring this Mac in line with the dotfiles repo. Safe to run as often as you like:
# it only installs what's missing and never upgrades or removes other packages.
# Usage: ~/dotfiles/update.sh   (or `dotupdate` once the configs are linked)

stop() { echo; echo "STOPPED: $1"; exit 1; }

main() {
  cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
  local here=$PWD

  # 1. Get the newest version, then restart so the newest copy of this script runs
  if [ "${1:-}" != "--pulled" ]; then
    echo "==> Getting the latest dotfiles"
    git pull --ff-only --autostash || stop "couldn't get the latest version (see the message above)."
    [ -z "$(git ls-files --unmerged)" ] || stop "your local edits clash with the new version. Run 'git status' to see where."
    exec "$here/update.sh" --pulled
  fi

  [ -x /opt/homebrew/bin/brew ] || stop "Homebrew isn't installed. Follow README.md first."
  eval "$(/opt/homebrew/bin/brew shellenv)"

  # 2. Install what's missing
  echo "==> Installing anything missing"
  brew update --quiet
  if brew list --cask wezterm >/dev/null 2>&1; then
    # The old and nightly WezTerm can't be installed together
    [ "${TERM_PROGRAM:-}" != "WezTerm" ] || stop "WezTerm has to be replaced. Quit it and run this in the Terminal app."
    brew fetch --cask wezterm@nightly && brew uninstall --cask wezterm || stop "couldn't replace the old WezTerm."
  fi
  local failed=""

  # Node comes from fnm. This is before the Brewfile so its npm packages land in fnm's Node.
  local node_major=26 node_bin="$HOME/.local/share/fnm/aliases/default/bin"
  brew list fnm >/dev/null 2>&1 || brew install fnm || stop "couldn't install fnm."
  if [[ "$("$node_bin/node" -v 2>/dev/null)" != "v$node_major."* ]]; then
    { fnm install "$node_major" && fnm default "$node_major"; } || stop "couldn't install Node $node_major."
  fi
  export PATH="$node_bin:$PATH"
  # corepack provides yarn and pnpm (Node 26 doesn't include it). pnpm stays on version 10.
  # "enable" creates the pnpm command, so it's last: if a step fails, the next run tries again
  if [ ! -x "$node_bin/pnpm" ]; then
    { npm install -g corepack && corepack install -g pnpm@10 && corepack enable yarn pnpm; } || failed=1
  fi

  brew bundle --no-upgrade --file="$here/brew/Brewfile" || failed=1

  # 3. Link the configs, moving aside any real file that's in the way
  echo "==> Linking configs"
  local src target stamp
  stamp=$(date +%Y%m%d-%H%M%S)
  while IFS= read -r src; do
    target="$HOME/${src#*/}"
    if { [ -e "$target" ] || [ -L "$target" ]; } && ! [ "$target" -ef "$src" ]; then
      mv "$target" "$target.backup-$stamp" || stop "couldn't move $target aside."
      echo "Kept your old file as $target.backup-$stamp"
    fi
  done < <(git ls-files -- '*/*' ':!brew' ':!tmux/CHEATSHEET.md' ':!tmux/.stow-local-ignore')
  # Finder leaves .DS_Store files around, which would clash with the ones in the home folder
  stow --no-folding --ignore='\.DS_Store' --target="$HOME" */ || stop "couldn't link the configs."

  # 4. tmux and AeroSpace keep running, so have them read the new configs now
  if tmux has-session 2>/dev/null; then
    tmux source-file "$HOME/.config/tmux/tmux.conf" || echo "tmux couldn't reload its config (see above)."
  fi
  aerospace reload-config >/dev/null 2>&1 || true

  [ -z "$failed" ] || stop "configs are linked, but some packages failed to install (see above). Run this again to retry."
  echo; echo "Done. Open a new terminal window to use the changes."
}

main "$@"
exit
