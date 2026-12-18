# dotfiles

Personal macOS development environment configuration for zsh, git, gitui, tmux, tmuxp, Claude Code, Alacritty, Ghostty, herdr, Vim, IdeaVim, Neovide, Karabiner, glow, Vivify and Homebrew.

## Stow packages

This repo is organised as top-level GNU Stow packages:

- `zsh/.zshrc`
- `git/.gitconfig`
- `tmux/.tmux.conf`
- `tmux/.local/bin/tmux-sessionizer`
- `claude/.claude/keybindings.json`
- `claude/.claude/statusline-command.sh`
- `alacritty/.config/alacritty/alacritty.toml`
- `ghostty/.config/ghostty/config`
- `herdr/.config/herdr/config.toml`
- `gitui/.config/gitui/theme.ron`
- `glow/.config/glow/styles/dark-customised.json`
- `neovide/.config/neovide/config.toml`
- `karabiner/.config/karabiner/karabiner.json`
- `vivify/.config/vivify/` (`config.json`, `style.css`, `plantuml.js`)
- `vim/.vimrc`
- `ideavim/.ideavimrc`

The `brew/` directory is repo support data, not a Stow package. It contains:

- `brew/brew_formulae.txt`
- `brew/brew_casks.txt`
- `brew/install_brew_packages.zsh`

Neovim configuration lives in a separate repository: [shaunwen/nvim](https://github.com/shaunwen/nvim).

## Setup

Machine-specific and work-specific settings stay out of this repo, in untracked files that the tracked configs load when present:

| File | Loaded by | Holds |
|---|---|---|
| `~/.gitconfig.local` | `git/.gitconfig` (`[include]`) | Extra git config, e.g. `includeIf` rules that switch to a work identity |
| `~/.zshenv.local` | `zsh/.zshenv` | Environment for every shell and GUI launch, e.g. `PROJECT_ROOTS`, `TMUX_SESSIONIZER_DIRS` (colon-separated folders for `tmux-sessionizer`, default `~/workspace:~/repos`) |
| `~/.zshrc.local` | `zsh/.zshrc` | Interactive-shell aliases, API keys and other private settings |
| `~/.config/tmuxp/*.yaml` | `tmuxp load <name>` | Session layouts, which name local project folders |

Create the parent directories first:

```sh
mkdir -p ~/.local/bin ~/.claude ~/.config/herdr ~/.config/gitui ~/.config/ghostty ~/.config/tmuxp ~/.config/neovide ~/.config/alacritty ~/.config/karabiner ~/.config/glow/styles
```

Preview the Stow operations:

```sh
cd ~/dotfiles
stow -nv zsh git gitui tmux claude vim ideavim neovide alacritty ghostty herdr karabiner glow vivify
```

If the dry-run is clean, apply it:

```sh
stow -Sv zsh git gitui tmux claude vim ideavim neovide alacritty ghostty herdr karabiner glow vivify
```

If you already have unmanaged files in `$HOME`, Stow will report conflicts instead of overwriting them. In that case, either:

- move or back up the conflicting target files first, then rerun `stow -Sv ...`
- or use `stow -Sv --adopt ...` if you explicitly want Stow to import the current target files into the package layout

The current `zsh` package also restores the expected `~/dotfiles/zsh/.zshrc` target, so an existing `~/.zshrc -> ~/dotfiles/zsh/.zshrc` symlink becomes valid again once this repo layout is in place.

To install the Homebrew package set:

```sh
cd brew
./install_brew_packages.zsh
```

`brew/install_brew_packages.zsh` installs both `brew_formulae.txt` and `brew_casks.txt`.

The package lists include the main tools this repo expects, such as `tmux`, `tmuxp`, `fzf`, `ripgrep`, `fd`, `gitui`, `mise`, `herdr`, `rio`, `karabiner-elements`, and Nerd Font casks. Alacritty is no longer installable through Homebrew (its cask is disabled for failing Gatekeeper), so install it from its GitHub releases if you still want it.

## Tmux

### Current tracked setup

The current `.tmux.conf` includes:

- `C-a` as the prefix instead of `C-b`
- pane splitting with `prefix + s` and `prefix + v`
- pane movement with `h`, `j`, `k`, `l`
- pane resizing with arrow keys
- `prefix + r` to reload config
- `prefix + e` to kill all other panes
- mouse support and `vi` copy mode
- clipboard support with `set -g set-clipboard on`
- TPM plugins:
  - `tmux-plugins/tpm`
  - `tmux-plugins/tmux-resurrect`
  - `tmux-plugins/tmux-continuum`
  - `sainnhe/tmux-fzf`
- `prefix + f` bound to the sessionizer script installed at `~/.local/bin/tmux-sessionizer`

Install TPM with:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

### Notes folded in from `tmux.md`

Useful tmux and tmuxp commands:

- save a session layout with tmuxp:
  `tmuxp freeze <session> -f yaml -o ~/.config/tmuxp/<session>.yaml`
- load a configured tmuxp session:
  `tmuxp load <session>`
- kill a tmux session:
  `tmux kill-ses -t <session>`

Quickly kill a session selected through `fzf`:

```sh
session=$(tmux list-sessions | fzf | cut -d ':' -f 1)
if [[ -n "$session" ]]; then
  tmux kill-session -t "$session"
fi
```

For mouse copy on macOS, these notes are still useful if you want explicit `pbcopy` integration in copy mode:

```tmux
unbind -T copy-mode MouseDragEnd1Pane
bind-key -T copy-mode-vi MouseDragEnd1Pane send -X copy-pipe-and-cancel "reattach-to-user-namespace pbcopy"
```

Older optional plugin notes that are not currently enabled in the tracked `.tmux.conf`:

```tmux
set -g @plugin 'christoomey/vim-tmux-navigator'
set -g @plugin 'jimeh/tmux-themepack'
set -g @themepack 'powerline/default/cyan'
```

## Alacritty

The Alacritty config uses:

- Catppuccin Macchiato colours
- `JetBrainsMono Nerd Font` at size `16`
- `TERM=xterm-256color`
- `Option` mapped as `Alt`
- macOS-style copy, paste, font scaling, fullscreen, and search shortcuts
- `selection.save_to_clipboard = true`
- scrollback history of `100000`

## herdr

`herdr/.config/herdr/config.toml` turns herdr's own agent popups off (`[ui.toast] delivery = "off"`), because on macOS they cannot bring Rio forward or select the agent's pane. Notifications come from the [herdr-focus-notify](https://github.com/yankewei/herdr-focus-notify) plugin instead, which is not tracked here:

```sh
herdr plugin install yankewei/herdr-focus-notify --yes
herdr plugin update herdr-focus-notify --yes    # later updates
```

From v0.9.0 the plugin posts through `terminal-notifier` (in `brew_formulae.txt`) itself and stores its focus command in each notification, so clicking one focuses its own pane. It prefers `terminal-notifier` on macOS 27 and later, where `alerter` cannot deliver notifications ([alerter#61](https://github.com/vjeantet/alerter/issues/61)), as long as `terminal-notifier` is on herdr's `PATH`, which Homebrew's `bin` is. The `alerter` stand-in this repo used to ship in `herdr/.local/bin/` did the same job for older plugin versions and was removed once that fix was released ([herdr-focus-notify#34](https://github.com/yankewei/herdr-focus-notify/issues/34)).

The plugin's notifications are silent. The only sound is herdr's own (`[ui.sound]`, on by default).

To jump to an agent from the keyboard, the agent sidebar is sorted by priority (`[ui] agent_panel_sort = "priority"`), so blocked and done agents sit at the top, and `prefix+shift+1..9` (`focus_agent`) focuses rows 1 to 9 of that list.

## Vivify

`vivify/.config/vivify/` configures [Vivify](https://github.com/jannis-baum/vivify), the Markdown previewer used from Neovim. `style.css` brightens the dark theme to GitHub's dark colours and puts diagrams on a white card. `plantuml.js` swaps each code block that starts with `@start` for an SVG from a local PlantUML server at `127.0.0.1:18080`; the Neovim config starts that server with the preview. If the server is not running, the blocks stay as code. Vivify reads these files when its server starts, so close the preview and wait about 10 seconds before reopening it after a change.

## Git, Ghostty, Glow and Neovide

`git/.gitconfig` tracks the user-level Git setup, including `delta` as the pager, `diff3` merge conflict style, and local aliases and githooks paths.

`ghostty/.config/ghostty/config` tracks a Catppuccin Macchiato Ghostty setup with JetBrainsMono Nerd Font Mono, zsh as the shell, and a few macOS-friendly keybindings.

`glow/.config/glow/styles/dark-customised.json` tracks the custom terminal markdown theme used by the `glow` CLI.

`neovide/.config/neovide/config.toml` currently pins the Neovide frontend to the Homebrew Neovim binary at `/opt/homebrew/bin/nvim`.

## Editor configs

`.vimrc` is the classic Vim setup in this repo. It uses `vim-plug`, `gruvbox`, FZF, NERDTree, EasyMotion, multiple cursors, commentary, and language support for JavaScript, TypeScript, GraphQL, and Rust.

`.ideavimrc` mirrors the same movement and editing style inside JetBrains IDEs, then layers on IntelliJ actions for navigation, refactoring, testing, debugging, and terminal access.

## Karabiner and GitUI

Karabiner currently handles:

- `Caps Lock` as `Escape` when tapped and `Left Control` when held
- `Ctrl + h/j/k/l` as arrow keys
- `fn` and `left_control` swaps on selected keyboards

GitUI uses a Catppuccin-style theme that matches the Alacritty palette.

## Notes

- `zsh/.zshrc` is tracked in this repo again and can be managed through Stow like the other packages.
- `brew/` stays as repo-local support data and should not be passed to `stow`.
- `dsh/profiles/` holds DeepSeek harness profile sources. Copy a profile into `~/.dsh/profiles/` instead of stowing it, because dsh installs the profile's `node_modules` next to its `package.json`.
- Keep employer names, work paths and credentials in the untracked `*.local` files listed under Setup, never in this repo.
