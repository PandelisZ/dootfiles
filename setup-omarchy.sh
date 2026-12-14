#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
command -v omarchy >/dev/null || { echo "Install Omarchy first: https://omarchy.org" >&2; exit 1; }
packages=false
tools=(tmux neovim fish git github-cli wl-clipboard ttf-jetbrains-mono-nerd)
args=()
for arg in "$@"; do
  case "$arg" in
    --packages) packages=true ;;
    --help) echo "Usage: $0 [--packages] [--dry-run] [--with-git] [--with-zsh]"; exit 0 ;;
    --with-zsh) tools+=(zsh fzf curl); args+=("$arg") ;;
    --dry-run|--with-git) args+=("$arg") ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done
# Never install packages during a preview.
if "$packages"; then
  if [[ " ${args[*]} " == *" --dry-run "* ]]; then
    echo "Would install: ${tools[*]}"
  else
    omarchy pkg add "${tools[@]}"
  fi
fi
bash "$repo/symlink.sh" "${args[@]}"
echo 'On a fresh machine: omarchy theme set vex'
echo 'Install pinned editor plugins: nvim --headless "+Lazy! restore" +qa'
