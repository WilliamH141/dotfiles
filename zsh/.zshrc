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

# Angular CLI autocompletion. Running ng is slow, so its output is saved to a file once
# (delete the file to refresh it)
if command -v ng >/dev/null; then
  ng_completion="$HOME/.cache/zsh/ng-completion.zsh"
  if [[ ! -s "$ng_completion" ]]; then
    mkdir -p "${ng_completion:h}"
    ng completion script > "$ng_completion"
  fi
  source "$ng_completion"
  unset ng_completion
fi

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

# Grey suggestions from history as you type (right arrow accepts)
[[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Secrets and settings for this Mac only (never goes in the dotfiles repo)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Colour commands as you type (has to stay last)
[[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
