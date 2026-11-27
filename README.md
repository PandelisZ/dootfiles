.___  __ /\                             .___             __          
|   |/  |)/ ______   _____   ____     __| _/____   _____/  |_  ______
|   \   __\/  ___/  /     \_/ __ \   / __ |/  _ \ /  _ \   __\/  ___/
|   ||  |  \___ \  |  Y Y  \  ___/  / /_/ (  <_> |  <_> )  |  \___ \ 
|___||__| /____  > |__|_|  /\___  > \____ |\____/ \____/|__| /____  >
               \/        \/     \/       \/                       \/ 

# It's my doots bruv

I'ts not gonna work for you they are mine

You can look if you want




## Start on Omarchy

Install Omarchy first, then clone and run:

```bash
git clone https://github.com/PandelisZ/dootfiles.git ~/w/dootfiles
cd ~/w/dootfiles
./setup-omarchy.sh --dry-run
./setup-omarchy.sh --packages
omarchy theme set vex
nvim --headless "+Lazy! restore" +qa
```

Run the package step in a terminal so Omarchy can request your sudo password.
Skip `--packages` when the tools are already installed. The theme command selects
Vex and its wallpaper; setup itself keeps the currently selected theme.

Setup links Neovim, tmux, Ghostty, WezTerm, Hyprland, the legacy Waybar config,
Alacritty, the Omarchy shell/bar config, and the Vex theme. Omarchy 4 uses
Quickshell for its bar; Waybar is retained for older setups, without starting it.
Packaged Omarchy defaults remain in `/usr/share/omarchy` and continue to load.

Existing configs are moved into `~/.local/state/dootfiles/backups/setup-*`
before replacement. Correct links are left alone on repeat runs. Backups of
symlinks preserve their original targets; keep an old checkout until you no
longer need those backups. To undo a link, remove that link and move its backed-up
file/directory/symlink back to the original path printed by setup.

`./symlink.sh` also works on macOS and supports `--skip-desktop`. Both scripts
support `--dry-run` and `--with-git`; Git config is opt-in because authentication
helpers and signing keys differ per machine. Keep credentials outside this repo.
`XDG_CONFIG_HOME` is respected. Rerun setup after moving the checkout.

## Keyboard and tmux

- Physical Alt and Super are swapped on both sides. Caps Lock is Compose.
- Physical Super + H/J/K/L focuses windows; add Shift to swap windows.
- Physical Alt + K opens Omarchy keybinding help.
- tmux prefix is Ctrl+A. Prefix then `|` splits horizontally and `-` vertically.
- Alt + arrow selects tmux panes. Mouse control is enabled.
- tmux uses fish when installed and supports RGB colors.

Hyprland keeps the other Omarchy bindings. The overrides replace the default
Super+J split toggle, Super+K help, and Super+L layout toggle; help is rebound.
Review `hypr/monitors.lua` on a different display: it currently includes a 4K
HDMI monitor at 1.5 scaling and a fallback at 1.6 scaling.

After editing Hyprland, run `hyprctl reload` and `hyprctl configerrors` from your
desktop session. Run `omarchy restart terminal` after terminal changes.
New tmux servers load the config automatically; reload an existing server with
`tmux source-file ~/.tmux.conf`. The Omarchy shell config hot-reloads.

## Rex keybindings

`./symlink.sh` links [rex/init.lua](rex/init.lua) on macOS and Linux. Run
`rex config reload` on the Rex server using the bindings. For remote sessions,
run setup and reload on the remote host itself.

- Ctrl+A then `|` splits right, and Ctrl+A then `-` splits down.
- Ctrl+A then `c` opens a tab, `n` and `p` switch tabs, and `z` toggles pane zoom.
- Alt + arrow focuses a Rex pane.
- Press Ctrl+A twice to send Ctrl+A to the shell or a nested tmux session.

## Keep the setup portable

Edit linked configs normally, then review `git diff` in this checkout. Only the
selected files are linked: the rest of `~/.config/omarchy` remains managed by
Omarchy. Generated current-theme files, credentials, browser profiles, caches,
and application state are deliberately outside the repo.

When adding another config, copy only the intended settings into a named folder
here, add a `link_config` entry to `symlink.sh`, and preview setup before applying.
Review changes before committing and pushing so the next machine gets them.
