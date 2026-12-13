# Homebrew: put brew and everything it installs on PATH (a new Mac doesn't by default).
# Also when it's behind Apple's folder: macOS does that in tmux, and you'd get its older git and bash
if [[ -x /opt/homebrew/bin/brew ]] && (( ${path[(i)/opt/homebrew/bin]} > ${path[(i)/usr/bin]} )); then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Tab completion (must come before anything that registers completions)
autoload -Uz compinit && compinit
# small letters also match capitals (doc finds Documents). an exact match wins
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}'

# fnm: picks the Node version, and switches by itself in folders with a .nvmrc
command -v fnm >/dev/null &&
  eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"

# Keep the Brewfile in step with brew install/uninstall. Only the packages named in
# the command are added or removed, so one Mac can't wipe out another Mac's entries.
brew() {
  command brew "$@" || return
  local file="$HOME/dotfiles/brew/Brewfile" action="$1" name kind entry
  [[ -f "$file" ]] || return 0
  case "$action" in
    install|uninstall|remove|rm) shift ;;
    *) return 0 ;;
  esac
  for name in "$@"; do
    [[ "$name" == -* ]] && continue
    # its name in the Brewfile, which can be longer (borders is felixkratz/formulae/borders)
    entry=$(awk -F'"' -v n="$name" '/^(brew|cask) "/ && ($2 == n || substr($2, length($2) - length(n)) == "/" n) { print $2; exit }' "$file")
    if [[ "$action" == install ]]; then
      [[ -n "$entry" ]] && continue
      # skip anything that didn't really get installed (like with --dry-run)
      if (( ! ${@[(Ie)--cask]} )) && command brew list --formula "$name" &>/dev/null; then
        kind=--formula
      elif command brew list --cask "$name" &>/dev/null; then
        kind=--cask
      else
        continue
      fi
      command brew bundle add "$kind" --file="$file" "$name" || continue
      # Homebrew refuses third-party taps (user/repo/name) unless marked trusted
      [[ "$name" == */*/* ]] && sed -i '' -E "s|^((brew\|cask) \"$name\")\$|\1, trusted: true|" "$file"
      echo "Brewfile: added $name"
    else
      [[ -n "$entry" ]] || continue
      command brew bundle remove --file="$file" "$entry" && echo "Brewfile: removed $entry"
    fi
  done
  return 0
}

# Update this Mac from the dotfiles repo
alias dotupdate="$HOME/dotfiles/update.sh"

# History: keep far more than the Mac's 1000 commands, and save each one right away
# so a new tab knows what you ran in the others
HISTSIZE=50000
SAVEHIST=50000
setopt INC_APPEND_HISTORY HIST_IGNORE_DUPS

# fzf: Ctrl-R history, Ctrl-T files (Alt-C is unbound; AeroSpace uses Alt, use `z` to cd)
if command -v fzf >/dev/null; then
  source <(fzf --zsh)
  # file search: include folders, skip system, app and generated ones
  fzf_skip=(
    Library Applications 'Photos Library.photoslibrary' .Trash .cache .npm .local .vscode
    .cargo .rustup .nuget .dotnet .net .gem .expo .codex .copilot
    .git node_modules Pods vendor .next .venv venv __pycache__ bin obj dist build
  )
  export FZF_DEFAULT_OPTS="--walker=file,dir,hidden --walker-skip='${(j:,:)fzf_skip}'"
  unset fzf_skip
  bindkey -r '\ec'
  bindkey -M viins -r '\ec'
  bindkey -M vicmd -r '\ec'
fi

# zoxide: smarter cd (use `z`)
if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh)"
  # no match: search the same folders with fzf, which can skip letters (`z dt` finds dotfiles)
  z() {
    local dir
    __zoxide_z "$@" 2>/dev/null && return
    [[ "$(zoxide query -- "$@" 2>/dev/null)" == "$PWD" ]] && return  # already there
    dir=$(zoxide query --list --exclude "$PWD" | fzf --height=40% --reverse --exit-0 --query "$*")
    case $? in
      0) cd "$dir" ;;
      1) echo "z: no folder found for '$*'" >&2; return 1 ;;
      *) return 1 ;;
    esac
  }
fi

# eza: ls with colours and icons (`command ls` for the original)
if command -v eza >/dev/null; then
  # options that eza doesn't have, or that mean something else there (like -t, sort by time),
  # go to the original. eza has --sort, --only-files and so on
  function ls {
    local arg
    for arg in "$@"; do
      [[ "$arg" == -- ]] && break
      [[ "$arg" == -[^-]* && "$arg" == *[CFPSWcefkpqstwy%]* ]] && { command ls -G "$@"; return }
    done
    eza --icons=auto --group-directories-first --git "$@"
  }
  alias ll="ls -la"
fi

# yazi: file manager. `y` opens it, and quitting with q leaves you in the folder you ended up in
y() {
  local tmp dir
  tmp=$(mktemp -t yazi-cwd) || return
  yazi "$@" --cwd-file="$tmp"
  dir=$(<"$tmp")
  rm -f -- "$tmp"
  [[ -n "$dir" && "$dir" != "$PWD" && -d "$dir" ]] && cd -- "$dir"
  return 0
}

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
