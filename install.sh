#!/usr/bin/env bash
# Symlink configs into place. Existing files are moved to <name>.bak-<timestamp>.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

if [[ "$(uname)" == "Darwin" ]]; then
  VSCODE_USER="$HOME/Library/Application Support/Code/User"
else
  VSCODE_USER="$HOME/.config/Code/User"
fi

link() { # src dest
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then echo "ok      $dest"; return; fi
  if [[ -e "$dest" || -L "$dest" ]]; then mv "$dest" "$dest.bak-$TS"; echo "backup  $dest.bak-$TS"; fi
  ln -s "$src" "$dest"; echo "link    $dest"
}

link "$REPO/ghostty/config"           "$HOME/.config/ghostty/config"
link "$REPO/ghostty/themes/marathon"  "$HOME/.config/ghostty/themes/marathon"
link "$REPO/ghostty/themes/marathon-light" "$HOME/.config/ghostty/themes/marathon-light"
link "$REPO/nvim"                     "$HOME/.config/nvim"
link "$REPO/starship/starship.toml"   "$HOME/.config/starship.toml"
link "$REPO/starship/starship-light.toml" "$HOME/.config/starship-light.toml"
link "$REPO/vscode/settings.json"     "$VSCODE_USER/settings.json"

if command -v code >/dev/null; then
  while read -r ext; do [[ -n "$ext" ]] && code --install-extension "$ext"; done < "$REPO/vscode/extensions.txt"
fi

echo
echo "Add this to ~/.zshrc (above any SDKMAN line) if not present:"
echo "  source \"$REPO/shell/marathon.zsh\""
echo "Install tools with: brew bundle --file=\"$REPO/Brewfile\""
