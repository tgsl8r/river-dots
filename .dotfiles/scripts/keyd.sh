#!/usr/bin/env bash
# Keyboard remapping with keyd: install /etc/keyd/default.conf and run the service.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v keyd >/dev/null || die "keyd is not installed (it is in packages/cli.txt)"

changed=0
install_etc etc/keyd/default.conf && changed=1

if ! systemctl is-enabled --quiet keyd.service; then
    log "enabling keyd.service"
    sudo systemctl enable --now keyd.service
elif ((changed)); then
    log "reloading keyd"
    sudo keyd reload
fi
