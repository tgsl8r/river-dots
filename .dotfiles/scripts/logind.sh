#!/usr/bin/env bash
# logind: lid switch behaviour (system/etc/systemd/logind.conf.d/60-lid.conf).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if install_etc etc/systemd/logind.conf.d/60-lid.conf; then
    # SIGHUP makes logind re-read its config; restarting it would end sessions.
    log "reloading systemd-logind"
    sudo systemctl kill -s HUP systemd-logind.service
fi
