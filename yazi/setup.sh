#!/bin/bash

source $DOTFILES/bootstrap.sh UPDATE "yazi" "$HOME/.config/yazi"

# Add yazi "e" function to .zshrc
cat <<'EOF' >> "$HOME/.zshrc"
function e() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
                builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
}
EOF
