# dotfiles

My personal macOS config files for:
- **AeroSpace** — tiling window manager
- **JankyBorders** — window borders for AeroSpace
- **WezTerm** — terminal emulator
- **Ghostty** — terminal emulator that always opens in tmux
- **tmux** — terminal multiplexer (shortcuts in [tmux/CHEATSHEET.md](tmux/CHEATSHEET.md))
- **Claude Code** — user settings, status line and the hook that signals WezTerm and tmux
- **Starship** — shell prompt
- **Zsh** — shell config and aliases
- **Git** — global git config and ignore

## Setup on a new Mac

Written for Apple Silicon. Run the steps in order, in the built-in Terminal app.

### 1. Install Apple's command line tools

```zsh
xcode-select --install
```

Wait for the installer window to finish before going on.

### 2. Clone the repo

It has to live at `~/dotfiles`, because `.zshrc` looks for the Brewfile there.

```zsh
git clone https://github.com/WilliamH141/dotfiles.git ~/dotfiles
```

### 3. Install Homebrew and all packages

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew bundle --file ~/dotfiles/brew/Brewfile
```

The `eval` line makes `brew` work in the current window. After step 4, `.zshrc` does it.

If something fails, the rest still installs. Run the last line again, then list
anything still missing with:

```zsh
brew bundle check --verbose --no-upgrade --file ~/dotfiles/brew/Brewfile
```

### 4. Symlink configs with Stow

```zsh
cd ~/dotfiles
stow --no-folding */
```

If Stow reports a conflict, it links nothing: a real file is already in the way. Move that
file aside and run Stow again, for example `mv ~/.zshrc ~/.zshrc.backup`.

`--no-folding` links individual files instead of whole folders. `~/.claude` must stay a
real folder, because Claude Code keeps its own history and sessions in it.

Then close Terminal and open **WezTerm**.

### 5. Finish by hand

These can't be stored in the repo:

- **AeroSpace:** open it once and allow it in System Settings > Privacy & Security >
  Accessibility. After that it starts at login.
- **Window borders:** `brew services start borders`
- **Claude Code:** `curl -fsSL https://claude.ai/install.sh | bash`, then run `claude` to
  sign in. Allow notifications for WezTerm when macOS asks.
- **GitHub:** `gh auth login`
- **tmux:** run `tmux` once. The first start downloads its plugins (tpm, the theme,
  resurrect, continuum and yank), so it takes a few seconds.
- **Key repeat** (log out and in afterwards):

  ```zsh
  defaults write -g KeyRepeat -int 2
  defaults write -g InitialKeyRepeat -int 15
  ```

- **Arc:** download from <https://arc.net>. Homebrew is dropping it on 2026-12-22.
- **Apps with AeroSpace workspaces but not in the Brewfile:** Spotify and Discord.
- **nvm** (only if you need several Node versions): see <https://github.com/nvm-sh/nvm>.
- **Monitors:** workspaces are assigned by screen position. If they land on the wrong screen,
  edit `[workspace-to-monitor-force-assignment]` in `aerospace/.aerospace.toml`.

## Keeping Macs in sync

`brew install` and `brew uninstall` update `brew/Brewfile` for the packages you name.
VS Code extensions and npm packages aren't tracked automatically; add them with
`brew bundle add --vscode <id>` or `--npm <name>` and `--file ~/dotfiles/brew/Brewfile`.

Commit and push on one Mac, then on the other run:

```zsh
dotupdate
```

It gets the latest version, installs only what's missing and links the configs. If a real
file is in the way, it's kept next to the new one as `<name>.backup-<date>`.

If that Mac's setup is older than `dotupdate`, run this once in the built-in Terminal app:

```zsh
cd ~/dotfiles && git stash && git pull && ./update.sh
```
