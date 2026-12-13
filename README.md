# dotfiles

My macOS setup: one folder per app, linked into place with Stow.

- **AeroSpace** — window manager
- **JankyBorders** — window borders
- **Ghostty** and **WezTerm** — terminals
- **tmux** — panes and tabs ([shortcuts](tmux/CHEATSHEET.md))
- **lazygit** — git in the terminal
- **yazi** — file manager in the terminal
- **Claude Code** — settings and status line
- **Starship** — prompt
- **Zsh** and **Git** — config
- **Brewfile** — apps and tools

## Update a Mac

```zsh
dotupdate
```

Gets the latest version, installs what's missing and links the configs. tmux and AeroSpace
reload by themselves. Then open a new terminal tab, and press Cmd+Shift+, in Ghostty to reload it.

## Save a change

Commit and push it, then run `dotupdate` on the other Mac.

`brew install` and `brew uninstall` update the Brewfile for you. Add VS Code extensions and
npm packages by hand:

```zsh
brew bundle add --vscode <id> --file ~/dotfiles/brew/Brewfile
brew bundle add --npm <name> --file ~/dotfiles/brew/Brewfile
```

## Set up a new Mac

For Apple Silicon. Use the built-in Terminal app.

**1. Install Homebrew:**

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

**2. Run the setup** (the folder has to be `~/dotfiles`):

```zsh
git clone https://github.com/WilliamH141/dotfiles.git ~/dotfiles
~/dotfiles/update.sh
```

If something fails, run `~/dotfiles/update.sh` again.

**3. Finish by hand:**

- **AeroSpace:** open it and allow it in Privacy & Security > Accessibility.
- **Window borders:** `brew services start borders`
- **GitHub:** `gh auth login`
- **Claude Code:** `curl -fsSL https://claude.ai/install.sh | bash`, then run `claude` to sign in.
- **Not in the Brewfile:** a browser, Spotify and Discord.
- **Key repeat** (log out and in afterwards):

  ```zsh
  defaults write -g KeyRepeat -int 2
  defaults write -g InitialKeyRepeat -int 15
  ```

**Workspaces on the wrong screen?** They're assigned by screen position. Edit
`[workspace-to-monitor-force-assignment]` in `aerospace/.aerospace.toml`.
