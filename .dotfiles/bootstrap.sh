#!/usr/bin/env bash
# Post-install, idempotent bootstrap for a minimal Arch/CachyOS install
#
#   ~/.dotfiles/bootstrap.sh [cli|wayland|all]    (default: cli)
#
# cli:     packages/cli.txt, submodules, rust toolchain, locale, login shell, keyd, power
# wayland: packages/wayland.txt, fonts, foot server, sway
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/scripts/lib.sh"

[[ $EUID -ne 0 ]] || die "run as your user, not root; sudo is used where needed"

stage_cli() {
    "$DOTFILES/scripts/power.sh" --remove-conflicts
    install_pkg_list "$DOTFILES/packages/cli.txt"
    "$DOTFILES/scripts/submodules.sh"
    "$DOTFILES/scripts/rust.sh"
    "$DOTFILES/scripts/locale.sh"
    "$DOTFILES/scripts/shell.sh"
    "$DOTFILES/scripts/keyd.sh"
    "$DOTFILES/scripts/logind.sh"
    "$DOTFILES/scripts/services.sh"
    "$DOTFILES/scripts/power.sh"
}

stage_wayland() {
    install_pkg_list "$DOTFILES/packages/wayland.txt"
    "$DOTFILES/scripts/fonts.sh"
    "$DOTFILES/scripts/foot.sh"
    "$DOTFILES/scripts/sway.sh"
    "$DOTFILES/scripts/mime.sh"
    "$DOTFILES/scripts/desktop.sh"
}

case ${1:-cli} in
cli) stage_cli ;;
wayland) stage_wayland ;;
all)
    stage_cli
    stage_wayland
    ;;
*) die "usage: bootstrap.sh [cli|wayland|all]" ;;
esac

log "done"
