# Core aliases I expect everywhere, alias fails quietly if a command isnt installed
alias mv='mv -v'
alias cls='clear'
alias b='btop'
alias cd..='cd ..'
# cd and open nvim
cn() {
  cd "$1" && nvim
}
# Timezone picker; args prefill the search, e.g. `tz paris`
tz() {
  tv tz ${*:+"--input=$*"}
}
# Tailscale account switcher
alias ts='tv tailscale'
alias wifi='nmcli dev wifi list'
# Current volume, e.g. 80% (or 80% muted)
alias vol="wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%.0f%%%s\\n\", \$2*100, /MUTED/ ? \" muted\" : \"\"}'"

# Git
alias g='git status --short'
alias gs='git status '
alias ga='git add '
alias ga.='git add .'
alias gb='git branch '
alias gc='git commit -m '
alias gac='git add . && git commit -m '
alias gd='git diff'
alias gds='git diff --staged'
if hash difft 2>/dev/null; then
  alias gdd='git -c diff.external="difft --color=always --width=$COLUMNS" diff --ext-diff'
fi
alias gpl='git pull'
alias gp='git push'
alias gco='git checkout '
alias lz='lazygit'
# git log in tv (args pass through, e.g. `gl main..feat -- src`); plain graph if tv is missing
gl() {
  if (( $+commands[tv] )) && git rev-parse --git-dir &>/dev/null; then
    GLOG_ARGS="${(j: :)${(qq)@}}" tv glog
  else
    git log --oneline --graph --decorate "$@"
  fi
}

# Add a Claude badge to README.md and create AI_USAGE.md (see functions/gai)
autoload -Uz $ZSHCONF/functions/gai

# ls with icons
alias l='eza --icons --group-directories-first'
alias ls='eza --icons --group-directories-first'
alias ll='eza --icons -l --group-directories-first'
alias la='eza --icons -a --group-directories-first'
alias lt='eza --icons -T'
alias lta='eza --icons -Ta'
# Vim
alias vim="n"
alias :w='exit'
alias :q='exit'
alias :Q='exit'
alias :wq='exit'

# nvim alias with venv support
n() {
  local venv_activated=0

  # Check if .venv exists in current directory
  if [[ -d .venv && -f .venv/bin/activate ]]; then
    source .venv/bin/activate
    venv_activated=1
  fi

  # Launch neovim with any passed arguments
  nvim "$@"

  # Deactivate venv after neovim exits (if we activated it)
  if [[ $venv_activated -eq 1 ]]; then
    deactivate
  fi
}

if hash wl-copy 2>/dev/null; then
  alias pwd="pwd && pwd | wl-copy -n"
fi

# nvim scratch buffer, fyi: configure nvim to handle NVIM_SCRATCH
alias ns="NVIM_SCRATCH=1 nvim +'setlocal buftype=nofile bufhidden=wipe noswapfile'"
