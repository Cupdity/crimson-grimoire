autoload -Uz add-zsh-hook compinit
cache=${XDG_CACHE_HOME:-$HOME/.cache}/crimson-grimoire
mkdir -p -- "$cache"
compinit -d "$cache/zcompdump"
HISTFILE=$cache/zsh-history
HISTSIZE=3000
SAVEHIST=3000
setopt append_history hist_ignore_dups auto_cd
bindkey -e

grimoire_prompt() {
  local branch
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
  branch=${branch//\%/%%}
  PROMPT="%F{#ff4b63}✿%f %F{#f5dadd}%n@%m%f %F{#ff7b8b}%~%f"
  [[ -z $branch ]] || PROMPT+="  %F{#d4a677}‹$branch›%f"
  PROMPT+=$'\n%F{#ff4b63}❯%f '
}
add-zsh-hook precmd grimoire_prompt
"${XDG_CONFIG_HOME:-$HOME/.config}/crimson-grimoire/briefing"
