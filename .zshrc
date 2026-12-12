# zmodload zsh/zprof
# Nick's Modular Zsh Config
ZSHCONF=${ZSHCONF:-${ZDOTDIR:-$HOME/.config/zsh}}

HISTFILE=~/.histfile
HISTSIZE=5000
SAVEHIST=$HISTSIZE

setopt interactivecomments # Ignore lines prefixed with '#'.
setopt hist_ignore_space # Prevent history entry if preceded with a space
setopt hist_ignore_dups # Ignore duplicates in history.
setopt sharehistory # Share history across terminals

# Detect agent shells
(( ${+CLAUDECODE} )) && ZSH_AGENT=1
ZSH_AGENT=${ZSH_AGENT:-0}

# Source environment variables
[[ -f $ZSHCONF/.env ]] && source $ZSHCONF/.env

# Core: loaded for every shell, agents included
for f in $ZSHCONF/core/*.zsh(N); do
    source $f
done
unset f

# Agents stop here
(( ZSH_AGENT )) && return

# Completions (preliminary)
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'

# Contents of /interactive, numeric prefixes set order
for f in $ZSHCONF/interactive/**/*.zsh(N); do
    source $f
done
unset f

# zprof
