#!/usr/bin/env bash
# System services the desktop relies on: NetworkManager (menunm) and Bluetooth (menubt).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

for unit in NetworkManager.service bluetooth.service; do
    if systemctl is-enabled --quiet "$unit"; then
        log "$unit is already enabled"
    else
        log "enabling $unit"
        sudo systemctl enable --now "$unit"
    fi
done
