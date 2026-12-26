# dotfiles

Configs for macOS and WSL (Ubuntu).

| | macOS | WSL |
|---|---|---|
| Packages | `Brewfile` | `apt/packages.txt` |
| Terminal | Ghostty | Windows Terminal |
| VS Code | symlinked settings | settings copied to Windows |
| Neovim, Starship, zsh | shared | shared |

## Setup on a new machine

### macOS
    brew bundle --file=Brewfile
    ./install.sh
Then add `source <repo>/shell/marathon.zsh` to `~/.zshrc`, and run `exec zsh`.

### WSL
    sudo apt update && sudo apt install $(cat apt/packages.txt)
    ./install.sh
    chsh -s "$(command -v zsh)"
Then add these to `~/.zshrc` (zsh doesn't read `~/.bashrc`), and open a new terminal:

    export PATH="$HOME/.local/bin:$PATH"
    source <repo>/shell/marathon.zsh

VS Code is set up only if it is installed on Windows. Its settings are copied, not
symlinked, so re-run `./install.sh` after changing `vscode/settings.json` or
`windows-terminal/marathon.json`.

`install.sh` adds the Marathon color schemes to Windows Terminal but doesn't touch your
settings. To use them, restart Windows Terminal, open its settings JSON (Ctrl+Shift+,),
and merge in:

    "theme": "system",
    "profiles": {
        "defaults": {
            "colorScheme": { "dark": "Marathon", "light": "Marathon Light" },
            "font": { "face": "JetBrains Mono", "size": 14 },
            "padding": "10, 8",
            "opacity": 94,
            "useAcrylic": true,
            "cursorShape": "filledBox"
        }
    }

JetBrains Mono has to be installed on Windows; leave out `font` to keep the default.
