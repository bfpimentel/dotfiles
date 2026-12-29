PS1='[\u@\h \W]\$ '

HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth
HISTTIMEFORMAT='%F %T  '
shopt -s autocd histappend

alias gst='lazygit'
alias visudo='sudo -E visudo'
alias cc='cd ~/.dotfiles'
alias ec='cd ~/.dotfiles && nvim .'
alias hm='nh home switch ~/.dotfiles'

if [[ "$OSTYPE" == darwin* ]]; then
    alias os='nh darwin switch ~/.dotfiles'
else
    alias os='nh os switch ~/.dotfiles'
fi

deploy() {
    local repo="${DOTFILES:-$HOME/.dotfiles}"
    command python3 "$repo/dotfiles/zsh/conf.d/deploy.py" "$@"
}

if command -v direnv >/dev/null; then
    eval "$(command direnv hook bash)"
fi

_dotfiles_bash_sync_history() {
    local status=$?
    if [[ -n ${HISTFILE-} ]] && builtin history -a && [[ -r $HISTFILE ]]; then
        builtin history -c
        builtin history -r
    fi
    return "$status"
}

if (( BASH_VERSINFO[0] > 5 || (BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] >= 1) )); then
    PROMPT_COMMAND+=(_dotfiles_bash_sync_history)
else
    PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND$'\n'}_dotfiles_bash_sync_history"
fi
