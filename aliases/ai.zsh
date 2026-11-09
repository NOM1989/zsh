# Generate content with m and mr (raw-version)
if hash claude 2>/dev/null; then
    zmodload zsh/zselect
    _ask() {
        local show=$1; shift
        local frames=⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏ i=0 start=$SECONDS reply
        claude -p --tools "" --no-session-persistence --model haiku \
            --effort low --system-prompt "Answer concisely." "$*" 2>&1 | {
            until zselect -t 10 -r 0; do
                printf '\r%s %ds' ${frames[i++%10+1]} $(( SECONDS - start )) >&2
            done
            printf '\r\e[K' >&2
            $show -
        }
    }
    alias mr='noglob _ask cat'
    hash glow 2>/dev/null && alias m='noglob _ask glow'
fi
