#!/usr/bin/env bash
# Put configs into place on macOS or WSL. Existing files are moved to <name>.bak-<timestamp>.
# Configs are symlinked, except those read by Windows apps (WSL only), which are copied:
# Windows can't follow symlinks created by WSL. Re-run this script after changing them.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

if [[ "$(uname)" == "Darwin" ]]; then
  PLATFORM=macos
elif grep -qi microsoft /proc/version 2>/dev/null; then
  PLATFORM=wsl
else
  echo "Unsupported platform: $(uname) (expected macOS or WSL)" >&2
  exit 1
fi

backup() { # dest
  if [[ -e "$1" || -L "$1" ]]; then mv "$1" "$1.bak-$TS"; echo "backup  $1.bak-$TS"; fi
}

link() { # src dest
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then echo "ok      $dest"; return; fi
  backup "$dest"
  ln -s "$src" "$dest"; echo "link    $dest"
}

copy() { # src dest
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if cmp -s "$src" "$dest"; then echo "ok      $dest"; return; fi
  backup "$dest"
  cp "$src" "$dest"; echo "copy    $dest"
}

# Run a Windows command line. Runs from a Windows directory because cmd.exe rejects
# WSL paths as cwd, and without stdin so it can't swallow the caller's input.
win_cmd() { (cd "$WIN_SYSTEM" && ./cmd.exe /c "$@" </dev/null 2>/dev/null | tr -d '\r'); }

install_extensions() { # command that runs VS Code's CLI
  local ext
  while read -r ext || [[ -n "$ext" ]]; do
    if [[ -n "$ext" ]]; then "$@" --install-extension "$ext" </dev/null; fi
  done < "$REPO/vscode/extensions.txt"
}

# Shared
link "$REPO/nvim"                         "$HOME/.config/nvim"
link "$REPO/starship/starship.toml"       "$HOME/.config/starship.toml"
link "$REPO/starship/starship-light.toml" "$HOME/.config/starship-light.toml"

if [[ "$PLATFORM" == macos ]]; then
  link "$REPO/ghostty/config"                "$HOME/.config/ghostty/config"
  link "$REPO/ghostty/themes/marathon"       "$HOME/.config/ghostty/themes/marathon"
  link "$REPO/ghostty/themes/marathon-light" "$HOME/.config/ghostty/themes/marathon-light"
  link "$REPO/vscode/settings.json"          "$HOME/Library/Application Support/Code/User/settings.json"
  if command -v code >/dev/null; then install_extensions code; fi
  PACKAGES_CMD="brew bundle --file=\"$REPO/Brewfile\""
else
  # The terminal and VS Code run on the Windows side.
  WIN_SYSTEM="$(wslpath 'C:\Windows\System32')"
  if ! LOCALAPPDATA_WIN="$(win_cmd 'echo %LOCALAPPDATA%')" || ! APPDATA_WIN="$(win_cmd 'echo %APPDATA%')"; then
    echo "Can't run Windows programs; is WSL interop enabled?" >&2
    exit 1
  fi
  copy "$REPO/windows-terminal/marathon.json" \
    "$(wslpath "$LOCALAPPDATA_WIN")/Microsoft/Windows Terminal/Fragments/dotfiles/marathon.json"

  if win_cmd 'where code' >/dev/null; then
    copy "$REPO/vscode/settings.json" "$(wslpath "$APPDATA_WIN")/Code/User/settings.json"
    install_extensions win_cmd code
  else
    echo "skip    VS Code (not installed on Windows; install it and re-run)"
  fi
  PACKAGES_CMD="sudo apt install \$(cat \"$REPO/apt/packages.txt\")"
fi

echo
echo "Add this to ~/.zshrc (above any SDKMAN line) if not present:"
echo "  source \"$REPO/shell/marathon.zsh\""
echo "Install tools with: $PACKAGES_CMD"
if [[ "$PLATFORM" == wsl ]]; then
  echo "Select the Marathon color schemes in Windows Terminal: see README.md"
fi
