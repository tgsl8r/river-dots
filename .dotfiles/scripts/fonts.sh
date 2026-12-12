#!/usr/bin/env bash
# Fonts: install the system-wide fontconfig defaults and check they resolve.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

MONO="AtkynsonMono Nerd Font Mono"

command -v fc-match >/dev/null || die "fontconfig is not installed"
# fc-list prints one line per font file matching the family; empty means not installed.
[[ -n $(fc-list "$MONO" family) ]] ||
    die "font '$MONO' not found (package otf-atkinsonhyperlegiblemono-nerd; check fc-list | grep -i atkynson)"

if install_etc etc/fonts/local.conf; then
    log "rebuilding font cache"
    sudo fc-cache -f
fi

actual=$(fc-match -f '%{family[0]}' monospace)
[[ $actual == "$MONO" ]] || die "monospace resolves to '$actual', expected '$MONO'"
log "monospace -> $actual"
