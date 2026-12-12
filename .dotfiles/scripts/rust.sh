#!/usr/bin/env bash
# Rust: make sure rustup has a default toolchain (stable unless one is already set).
# rustup comes from packages/cli.txt.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v rustup >/dev/null || die "rustup is not installed (it is in packages/cli.txt)"

if default=$(rustup default 2>/dev/null) && [[ -n $default && $default != *"no default"* ]]; then
    log "rust default toolchain: ${default%% *}"
else
    log "installing the stable rust toolchain"
    rustup default stable
fi
