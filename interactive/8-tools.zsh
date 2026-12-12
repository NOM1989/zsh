# Eval if installed
hash zoxide 2>/dev/null && eval "$(zoxide init zsh --cmd cd)"
hash starship 2>/dev/null && eval "$(starship init zsh)"

# Carapace - Completions with descriptions
if hash carapace 2>/dev/null; then
    zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
    zstyle ':completion:*:git:*' group-order 'main commands' 'alias commands' 'external commands'
    export CARAPACE_MATCH=1
    source <(carapace _carapace)
fi
