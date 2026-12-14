#!/usr/bin/env bash
set -euo pipefail

# Resolve the script itself, including invocation through a symlink.
script=${BASH_SOURCE[0]}
while [[ -L "$script" ]]; do
  script_dir=$(cd -- "$(dirname -- "$script")" && pwd -P)
  script=$(readlink -- "$script")
  [[ "$script" = /* ]] || script="$script_dir/$script"
done
doot_dir=$(cd -- "$(dirname -- "$script")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
skip_desktop=false
with_git=false
with_zsh=false
dry_run=false
for arg in "$@"; do
  case "$arg" in
    --skip-desktop) skip_desktop=true ;;
    --with-git) with_git=true ;;
    --dry-run) dry_run=true ;;
    --with-zsh) with_zsh=true ;;
    --help) echo "Usage: $0 [--skip-desktop] [--with-git] [--with-zsh] [--dry-run]"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done
backup_dir=""

link_config() {
  local source="$doot_dir/$1" target="$2" backup
  if [[ -L "$target" && "$(readlink -- "$target")" == "$source" ]]; then
    printf 'Already linked: %s\n' "$target"
    return
  fi
  [[ -e "$source" ]] || { echo "Missing source: $source" >&2; exit 1; }
  if "$dry_run"; then
    printf 'Would link (backing up existing config): %s -> %s\n' "$target" "$source"
    return
  fi
  mkdir -p -- "$(dirname -- "$target")"
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ -z "$backup_dir" ]]; then
      mkdir -p -- "$HOME/.local/state/dootfiles/backups"
      backup_dir=$(mktemp -d "$HOME/.local/state/dootfiles/backups/setup-XXXXXXXX")
    fi
    backup="$backup_dir$target"
    mkdir -p -- "$(dirname -- "$backup")"
    mv -- "$target" "$backup"
    printf 'Backed up: %s -> %s\n' "$target" "$backup"
  fi
  ln -s -- "$source" "$target"
  printf 'Linked: %s -> %s\n' "$target" "$source"
}

if "$with_zsh"; then
  omz="$HOME/.oh-my-zsh"
  if "$dry_run"; then
    [[ -f "$omz/oh-my-zsh.sh" ]] || echo "Would install Oh My Zsh in $omz"
  else
    for tool in zsh fzf git curl; do
      command -v "$tool" >/dev/null || { echo "Install $tool first" >&2; exit 1; }
    done
    if [[ ! -f "$omz/oh-my-zsh.sh" ]]; then
      if [[ -e "$omz" || -L "$omz" ]]; then
        echo "Incomplete Oh My Zsh installation: inspect $omz before retrying" >&2
        exit 1
      fi
      installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
      # Keep the installer's template separate from the user's real .zshrc.
      (
        tmp=$(mktemp -d)
        trap 'rm -rf -- "$tmp"' EXIT
        ZDOTDIR="$tmp" ZSH="$omz" sh -c "$installer" "" --unattended --keep-zshrc
      )
      [[ -f "$omz/oh-my-zsh.sh" ]] || { echo "Oh My Zsh installation failed" >&2; exit 1; }
    fi
  fi
  link_config zsh/zshrc "${ZDOTDIR:-$HOME}/.zshrc"
fi

link_config wezterm/init.lua "$HOME/.wezterm.lua"
link_config ghostty/config "$config_dir/ghostty/config"
link_config nvim "$config_dir/nvim"
link_config tmux/tmux.conf "$HOME/.tmux.conf"
link_config tmux/tmux.conf "$config_dir/tmux/tmux.conf"
link_config rex/init.lua "$config_dir/rex/init.lua"
# Git authentication and signing can differ between machines; opt in explicitly.
if "$with_git"; then
  link_config gitconfig/dotgitconfig "$HOME/.gitconfig"
  link_config gitconfig/gitignore "$HOME/.gitignore"
fi

if ! "$skip_desktop"; then
  case "$(uname -s)" in
    Linux)
      link_config hypr "$config_dir/hypr"
      link_config waybar "$config_dir/waybar"
      if command -v omarchy >/dev/null 2>&1; then
        link_config alacritty/alacritty.toml "$config_dir/alacritty/alacritty.toml"
        link_config omarchy/shell.json "$config_dir/omarchy/shell.json"
        link_config omarchy/themes/vex "$config_dir/omarchy/themes/vex"
      fi
      ;;
    Darwin) link_config aerospace/aerospace.toml "$HOME/.aerospace.toml" ;;
  esac
fi
