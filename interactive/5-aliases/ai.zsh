# Generate content with claude
if hash claude 2>/dev/null; then
    zmodload zsh/zselect

    # _ask <display-cmd> <model> <prompt...>: run claude with a spinner, pipe reply to display-cmd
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

    # glow at terminal width, capped at 120 (worked out per call, so resizes apply)
    _glow() { glow -w $(( COLUMNS < 120 ? COLUMNS : 120 )) - }

    # _input <preview-cmd> <question> [text...]: print the text to send, from args, else piped
    # input, else the clipboard (previewed with preview-cmd, then asks question [Y/n]).
    # Returns 1 if cancelled.
    # Prompts and previews go to stderr so callers can capture the text with $(...).
    _input() {
        local preview=$1 question=$2; shift 2
        local text=$* clip reply
        if (( ! $# )); then
            if [[ -t 0 ]]; then text=$(wl-paste -n 2>/dev/null) clip=1
            else text=$(<&0)
            fi
        fi

        # tidy: drop trailing spaces, outer blank lines and common indent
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

        if (( clip )); then  # preview first 20 lines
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
fi

# Aliases
if hash claude 2>/dev/null; then
    alias mraw='noglob _ask cat haiku'
    if hash glow 2>/dev/null; then
        alias m='noglob _ask _glow haiku'
        alias me='noglob _me'
        alias mr='noglob _mr'
    fi

    # Keep m/me/mr/mraw out of $HISTFILE (still recallable in this session)
    _ask_nohist() { [[ ${1%%$'\n'} != (m|me|mr|mraw)(|[[:space:]]*) ]] || return 2 }
    autoload -Uz add-zsh-hook
    add-zsh-hook zshaddhistory _ask_nohist
fi
