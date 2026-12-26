# Marathon theme (dark/light follows macOS or Windows appearance): prompt, ls and bat colors. Source from ~/.zshrc.
if [[ "$OSTYPE" == darwin* ]]; then
  _marathon_is_dark() { [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]] }
  export CLICOLOR=1
else
  # WSL: ask the Windows registry. Assumes dark if it can't be read.
  _marathon_reg="$(wslpath 'C:\Windows\System32\reg.exe' 2>/dev/null)"
  _marathon_is_dark() {
    [[ "$("$_marathon_reg" query 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' /v AppsUseLightTheme 2>/dev/null </dev/null)" != *0x1* ]]
  }
  alias ls="ls --color=auto"
fi
_marathon_starship() {
  if _marathon_is_dark; then
    export STARSHIP_CONFIG="$HOME/.config/starship.toml"
  else
    export STARSHIP_CONFIG="$HOME/.config/starship-light.toml"
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _marathon_starship
_marathon_starship
eval "$(starship init zsh)"
export LSCOLORS="GxfxCxdxexegedabagacad"
export LS_COLORS="di=1;36:ln=35:ex=1;32:so=32:pi=33:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"
export BAT_THEME="ansi"
# Debian/Ubuntu ship bat as batcat
if (( ! $+commands[bat] && $+commands[batcat] )); then
  alias bat="batcat"
  alias cat="batcat --paging=never"
else
  alias cat="bat --paging=never"
fi
