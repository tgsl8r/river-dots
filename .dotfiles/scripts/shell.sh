#!/usr/bin/env bash
# Make zsh the login shell. Config lives in ~/.zshenv -> ~/.config/zsh (ZDOTDIR).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

zsh=/usr/bin/zsh
[[ -x $zsh ]] || die "zsh is not installed (it is in packages/cli.txt)"
grep -qx "$zsh" /etc/shells || die "$zsh is not listed in /etc/shells"

current=$(getent passwd "$USER" | cut -d: -f7)
if [[ $current == "$zsh" ]]; then
    log "login shell is already $zsh"
else
    log "changing login shell for $USER: $current -> $zsh"
    sudo chsh -s "$zsh" "$USER"
    log "log out and back in for the new shell to take effect"
fi
