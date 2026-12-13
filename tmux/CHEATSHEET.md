# tmux cheat sheet

**Prefix** is **Ctrl+A**. "Prefix x" means: press Ctrl+A, let go, then press x.

Ctrl+A normally means "go to the start of the line". To do that inside tmux, press
Ctrl+A twice. Ctrl+Space also still works as a prefix (the WezTerm shortcuts use it).

New panes and windows open in the folder you're in.

## Ghostty shortcuts (no prefix needed)

Ghostty opens straight into the tmux session you used last. A second window (Cmd+N) opens the
last one that isn't open yet. If there isn't one, it makes a new one called "main" (then "main-2"). These Ghostty keys press the tmux prefix for you.

| Keys | Same as | What it does |
| --- | --- | --- |
| Cmd+D | Prefix \ | Split into left and right |
| Cmd+Shift+D | Prefix - | Split into top and bottom |
| Cmd+H / J / K / L | Prefix h / j / k / l | Move to the pane left / below / above / right |
| Cmd+Ctrl+H / J / K / L | Prefix H / J / K / L | Resize the pane towards the left / down / up / right. Hold the keys to keep resizing |
| Cmd+Shift+Enter | Prefix z | Zoom the pane, press again to unzoom |
| Cmd+T | Prefix c | New window |
| Cmd+Shift+T | Prefix t | Show or hide the floating scratch terminal for this project |
| Cmd+O | Prefix o | Open or close the project switcher (zoxide folders and open sessions) |
| Cmd+G | Prefix g | Open lazygit in a floating window |
| Cmd+W | Prefix x | Close the pane. Instant at a shell prompt; asks y/n first if something is running (like Claude Code or a background job). Closing the last pane closes the window |
| Cmd+Shift+W | Prefix & | Close the whole window (tab), always asks y/n first |
| Cmd+1 to Cmd+9 | Prefix 1 to 9 | Go to window 1 to 9 |
| Ctrl+Tab | Prefix ` | Go back to the last window you were in |
| Ctrl+` | Prefix Tab | Go back to the last pane you were in |
| Ctrl+Shift+Tab | Prefix S | Switch to the last session (project) you were in |
| Cmd+Left | Prefix Ctrl+A | Go to the start of the line |
| Option+Left / Option+Right | | Jump back / forward one word (left Option key) |

To close Ghostty itself, use Cmd+Q (Cmd+Shift+W now closes a tmux window). tmux keeps running in the
background, so everything is still there next time you open Ghostty.

## WezTerm shortcuts (no prefix needed)

When tmux is running, these WezTerm keys press the tmux prefix for you. When tmux isn't
running, they do their usual WezTerm job (shown in the last column).

| Keys | In tmux, same as | What it does in tmux | Without tmux |
| --- | --- | --- | --- |
| Cmd+D | Prefix \ | Split into left and right | Split WezTerm left and right |
| Cmd+Shift+D | Prefix - | Split into top and bottom | Split WezTerm top and bottom |
| Cmd+H / J / K / L | Prefix h / j / k / l | Move to the pane left / below / above / right | Cmd+H hides WezTerm, Cmd+K clears the scrollback, Cmd+J and Cmd+L do nothing special |
| Cmd+Shift+Enter | Prefix z | Zoom the pane, press again to unzoom | Zoom the WezTerm pane |
| Ctrl+1 to Ctrl+9 | Prefix 1 to 9 | Go to window 1 to 9 | Go to WezTerm tab 1 to 8; Ctrl+9 goes to the last tab |
| Ctrl+Tab | Prefix Tab | Go back to the last pane you were in | Go back to the last WezTerm pane |
| Ctrl+` | Prefix ` | Go back to the last window you were in | Go back to the last WezTerm tab |

## Sessions

| Keys | What it does |
| --- | --- |
| Prefix o | Pick a project from a fuzzy list of your zoxide folders and open sessions. Opens it, or switches to it if it's already open. If another open project has the same name, the parent folder is added (home/api). Type to filter, Enter to open, Esc or Prefix o again to cancel |
| Prefix s | List all sessions to switch between (Prefix w lists their windows too) |
| Prefix S | Switch to the last session (project) you were in; press again to flip back |
| Prefix t | Show or hide a floating scratch terminal for this project. It's its own session ("scratch@" plus the project's name), so what you ran there is still there next time. Prefix t inside it hides it; typing `exit` closes it for good. Closing the project closes its scratch too, and stops anything running in it |
| Prefix $ | Rename this session |
| Prefix d | Detach: leave tmux, which keeps running in the background (`tmux attach` to come back) |
| Prefix Ctrl+s | Save all sessions now (they're also saved every 15 minutes) |
| Prefix Ctrl+r | Restore the last saved sessions (happens by itself when tmux starts) |

Closing the last window of a session switches you to another session instead of leaving tmux.

Inside scratch, Prefix o hides scratch and then opens the project list. The other keys that switch or
rename projects (Prefix s, S, w and $) only tell you to hide scratch first.

## Windows (the tabs in the top bar)

| Keys | What it does |
| --- | --- |
| Prefix c | New window |
| Prefix 1 to 9 | Go to window 1 to 9 |
| Prefix n / Prefix p | Next / previous window |
| Prefix ` | Go back to the last window you were in |
| Prefix , | Rename this window. Your name stays; the window no longer renames itself |
| Prefix < / Prefix > | Move this window one place left / right in the bar. Keep pressing < or > to keep moving |
| Prefix & | Close this window (always asks y/n first) |
| Prefix ! | Move this pane out into a window of its own |

Windows name themselves after what's running: the folder name when it's just the shell,
`claude` for Claude Code, otherwise the program (lazygit, node for `npm run`, and so on).

An orange dot before a window's name means Claude Code finished there or needs your
input. It goes away when you visit the window.

If that happens in another project, its name shows in the top bar on the right, like "● api".
Press Cmd+O to go there. It goes away once you visit the window.

## Panes (splits inside a window)

| Keys | What it does |
| --- | --- |
| Prefix \ | Split into left and right |
| Prefix - | Split into top and bottom |
| Prefix h / j / k / l | Move to the pane left / below / above / right |
| Prefix H / J / K / L | Resize towards the left / down / up / right. Keep pressing the letter to keep resizing |
| Prefix z | Zoom the pane to fill the window, press again to unzoom |
| Prefix Tab | Go back to the last pane you were in |
| Prefix x | Close this pane. Closes straight away at a shell prompt; asks y/n first if something is running (like Claude Code, a script or a background job) |
| Prefix Space | Rearrange the panes into the next layout (press again to cycle through layouts) |
| Prefix q | Show pane numbers; press a number to jump to that pane |

The pane you're in has a bright blue border.

## Copying text

| Keys | What it does |
| --- | --- |
| Prefix [ | Enter copy mode (scroll back and select text) |
| h j k l, arrows, Ctrl+u / Ctrl+d | Move around in copy mode |
| / and ? | Search down / up in copy mode (n for the next match) |
| v | Start selecting |
| y | Copy the selection to the macOS clipboard and leave copy mode |
| Esc | Clear the selection but stay in copy mode |
| q | Leave copy mode |
| Prefix ] | Paste the last thing copied in tmux |
| Prefix y | Copy the current command line to the clipboard |
| Prefix Y | Copy the pane's current folder path to the clipboard |

## Mouse

- Click a pane or window to switch to it.
- Drag a border to resize panes.
- Scroll to go back through the output.
- Drag to select text. It's copied to the clipboard when you let go.
- In Claude Code, let go inside its pane or it won't copy. The highlight stays until you click.

## Tools

| Keys | What it does |
| --- | --- |
| Prefix g | Open lazygit in a floating window, in the current folder (q to close) |
| Prefix r | Reload the tmux config |
| Prefix ? | List every shortcut |
| Prefix : | Type a tmux command |
| Prefix Ctrl+A | Send a real Ctrl+A to the program (go to the start of the line) |
| Prefix I | Install plugins added to the config |
| Prefix U | Update plugins |
