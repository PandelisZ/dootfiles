#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
command -v omarchy >/dev/null || { echo "Install Omarchy first: https://omarchy.org" >&2; exit 1; }
packages=false
args=()
for arg in "$@"; do
  case "$arg" in
    --packages) packages=true ;;
    --help) echo "Usage: $0 [--packages] [--dry-run] [--with-git]"; exit 0 ;;
    --dry-run|--with-git) args+=("$arg") ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done
# Never install packages during a preview.
if "$packages"; then
  if [[ " ${args[*]} " == *" --dry-run "* ]]; then
    echo 'Would install: tmux neovim fish git github-cli wl-clipboard ttf-jetbrains-mono-nerd'
  else
    omarchy pkg add tmux neovim fish git github-cli wl-clipboard ttf-jetbrains-mono-nerd
  fi
fi
bash "$repo/symlink.sh" "${args[@]}"
echo 'On a fresh machine: omarchy theme set vex'
echo 'Install pinned editor plugins: nvim --headless "+Lazy! restore" +qa'
