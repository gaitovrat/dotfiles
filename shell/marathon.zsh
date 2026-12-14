# Marathon theme (dark/light follows macOS appearance): prompt, ls and bat colors. Source from ~/.zshrc.
_marathon_starship() {
  if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
    export STARSHIP_CONFIG="$HOME/.config/starship.toml"
  else
    export STARSHIP_CONFIG="$HOME/.config/starship-light.toml"
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _marathon_starship
_marathon_starship
eval "$(starship init zsh)"
export CLICOLOR=1
export LSCOLORS="GxfxCxdxexegedabagacad"
export LS_COLORS="di=1;36:ln=35:ex=1;32:so=32:pi=33:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"
export BAT_THEME="ansi"
alias cat="bat --paging=never"
