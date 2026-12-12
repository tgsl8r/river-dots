#!/usr/bin/env bash
# sway session services: enable the user units in ~/.config/systemd/user that
# sway-session.target starts (started from the sway config). sway itself starts
# from ~/.config/zsh/.zprofile on tty1.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v sway >/dev/null || die "sway is not installed (it is in packages/wayland.txt)"

UNITS=(
    mako.service
    kanshi.service
    swayidle.service
    autotiling.service
    cliphist@text.service
    cliphist@image.service
)

[[ -f $HOME/.config/systemd/user/sway-session.target ]] || die "sway-session.target is missing (check out the dotfiles first)"
systemctl --user daemon-reload

for unit in "${UNITS[@]}"; do
    if systemctl --user is-enabled --quiet "$unit"; then
        log "$unit is already enabled"
    else
        log "enabling $unit (user unit)"
        systemctl --user enable "$unit"
    fi
done
log "start sway by logging in on tty1"
