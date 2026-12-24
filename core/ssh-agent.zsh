# Use the systemd ssh-agent if present, unless this is a forwarded agent over SSH
if [[ -S $XDG_RUNTIME_DIR/ssh-agent && ( -z $SSH_AUTH_SOCK || -z $SSH_CONNECTION ) ]]; then
    export SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/ssh-agent
fi
