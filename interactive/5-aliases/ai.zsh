# Generate content with claude
if hash claude 2>/dev/null; then
  zmodload zsh/zselect

  # _ask <display-cmd> <model> <prompt...>
  _ask() {
    local show=$1 model=$2; shift 2
    local frames=⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ i=0 start=$SECONDS reply
    claude -p --tools "" --no-session-persistence --model $model \
      --effort low --system-prompt "Answer concisely, without preamble." "$*" 2>&1 | {
      until zselect -t 10 -r 0; do
        printf '\r%s %ds' ${frames[i++%10+1]} $(( SECONDS - start )) >&2
      done
      printf '\r\e[K' >&2
      $show -
    }
  }

  _glow() { glow -w $(( COLUMNS < 120 ? COLUMNS : 120 )) - }

  # _input <preview-cmd> <question> [text...]: text from args, stdin, or confirmed clipboard
  _input() {
    local preview=$1 question=$2; shift 2
    local text=$* clip reply
    if (( ! $# )); then
      if [[ -t 0 ]]; then text=$(wl-paste -n 2>/dev/null) clip=1
      else text=$(<&0)
      fi
    fi

    # strip trailing spaces, outer blank lines, common indent
    setopt localoptions extendedglob
    local lines=( "${(@)${(@f)text}%%[[:space:]]#}" ) l ind min=999
    while (( $#lines )) && [[ -z $lines[1] ]]; do shift lines; done
    while (( $#lines )) && [[ -z $lines[-1] ]]; do lines[-1]=(); done
    for l in $lines; do
      ind=${l%%[^[:space:]]*}
      (( $#ind < min )) && min=$#ind
    done
    lines=( "${(@)lines/#[[:space:]](#c$min)}" )
    text=${(F)lines}
    [[ -n $text ]] || { print -u2 'failed: nothing to send'; return 1 }

    if (( clip )); then
      print -r -- ${(F)lines[1,20]} | $preview >&2
      (( $#lines > 20 )) && print -u2 "  … $(( $#lines - 20 )) more lines"
      read -k1 "reply?$question [Y/n] "
      [[ $reply == $'\n' ]] || print -u2
      [[ $reply == ($'\n'|[Yy]) ]] || return 1
    fi
    print -r -- $text
  }

  _bat() { bat --paging=never --decorations=always --style=grid,numbers }

  # me: explain code; mr: rephrase prose
  _me() {
    local code; code=$(_input _bat 'Ask Claude to explain?' "$@") || return
    _ask _glow haiku "Briefly explain what this means, including any unfamiliar syntax:"$'\n\n'"$code"
  }
  _mr() {
    local text; text=$(_input _glow 'Ask Claude to rephrase?' "$@") || return
    _ask _glow sonnet "Rephrase, merging only repeated points. Keep every idea, the tone and point of view. Output only the new text:"$'\n\n'"$text"
  }

  # print, and copy if it is a commit message rather than an error
  _copy_commit() {
    local out=$(<&0)
    print -r -- $out
    [[ $out == (feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(|\(*\))(|!):\ * ]] || return 1
    print -rn -- $out | wl-copy
  }

  # mc: suggest and copy a commit message for the staged changes, args are extra context
  _mc() {
    local diff; diff=$(git diff --staged --no-ext-diff --no-color --stat --patch) || return
    [[ -n $diff ]] || { print -u2 'failed: nothing staged'; return 1 }
    local prompt="Suggest one Conventional Commits subject line for the staged diff: type(optional-scope): description.
Types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert.
Imperative mood, lowercase description, no trailing full stop, under 72 characters.
Match the scopes used in the recent commits. Output only the subject line, as plain text."
    (( $# )) && prompt+=$'\n\n'"Context from the author: $*"
    prompt+=$'\n\n'"Recent commits:"$'\n'"$(git log -15 --format=%s 2>/dev/null)"
    # one argument can't exceed 128KB, so cut long diffs
    _ask _copy_commit haiku "$prompt"$'\n\n'"Staged diff:"$'\n'"${diff[1,30000]}"
  }
fi

# Aliases
if hash claude 2>/dev/null; then
  alias mraw='noglob _ask cat haiku'
  alias mc='noglob _mc'
  if hash glow 2>/dev/null; then
    alias m='noglob _ask _glow haiku'
    alias me='noglob _me'
    alias mr='noglob _mr'
  fi

  # keep out of $HISTFILE
  _ask_nohist() { [[ ${1%%$'\n'} != (m|mc|me|mr|mraw)(|[[:space:]]*) ]] || return 2 }
  autoload -Uz add-zsh-hook
  add-zsh-hook zshaddhistory _ask_nohist
fi

alias c='claude'
alias cr='claude -c'
# Sort uncommitted dotfiles changes into suggested commits (see functions/dotsup)
autoload -Uz $ZSHCONF/functions/dotsup
