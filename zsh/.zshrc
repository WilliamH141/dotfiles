# Homebrew: put brew and everything it installs on PATH (a new Mac doesn't by default)
if ! whence -p brew >/dev/null && [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Tab completion (must come before anything that registers completions)
autoload -Uz compinit && compinit

# nvm (optional: without it, Homebrew's node is used)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"

# Load Angular CLI autocompletion.
command -v ng >/dev/null && source <(ng completion script)

# Keep the Brewfile in step with brew install/uninstall. Only the packages named in
# the command are added or removed, so one Mac can't wipe out another Mac's entries.
brew() {
  command brew "$@" || return
  local file="$HOME/dotfiles/brew/Brewfile" action="$1" name kind
  [[ -f "$file" ]] || return 0
  case "$action" in
    install|uninstall|remove|rm) shift ;;
    *) return 0 ;;
  esac
  for name in "$@"; do
    [[ "$name" == -* ]] && continue
    if [[ "$action" == install ]]; then
      kind=--formula
      command brew list --cask "$name" &>/dev/null && kind=--cask
      grep -qE "^(brew|cask) \"$name\"" "$file" && continue
      command brew bundle add "$kind" --file="$file" "$name" || continue
      # Homebrew refuses third-party taps (user/repo/name) unless marked trusted
      [[ "$name" == */*/* ]] && sed -i '' -E "s|^((brew\|cask) \"$name\")\$|\1, trusted: true|" "$file"
      echo "Brewfile: added $name"
    else
      command brew bundle remove --file="$file" "$name" && echo "Brewfile: removed $name"
    fi
  done
  return 0
}

# Update this Mac from the dotfiles repo
alias dotupdate="$HOME/dotfiles/update.sh"

# fzf: Ctrl-R history, Ctrl-T files (Alt-C is unbound; AeroSpace uses Alt, use `z` to cd)
if command -v fzf >/dev/null; then
  source <(fzf --zsh)
  bindkey -r '\ec'
  bindkey -M viins -r '\ec'
  bindkey -M vicmd -r '\ec'
fi

# zoxide: smarter cd (use `z`)
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# lazygit: use the dotfiles config (macos default is ~/Library/Application Support/lazygit)
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"

# Starship prompt (its default location is ~/.config/starship.toml, so point it at ours)
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
command -v starship >/dev/null && eval "$(starship init zsh)"
