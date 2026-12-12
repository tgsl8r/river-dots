#!/usr/bin/env bash
# System locale: generate it if needed, then set it with localectl.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

LOCALE=en_GB.UTF-8
CHARSET=UTF-8

# The locale must be uncommented in /etc/locale.gen and generated before use.
if ! grep -qx "$LOCALE $CHARSET" /etc/locale.gen; then
    if grep -qx "#$LOCALE $CHARSET" /etc/locale.gen; then
        log "enabling $LOCALE in /etc/locale.gen"
        sudo sed -i "s/^#$LOCALE $CHARSET\$/$LOCALE $CHARSET/" /etc/locale.gen
    else
        log "adding $LOCALE to /etc/locale.gen"
        echo "$LOCALE $CHARSET" | sudo tee -a /etc/locale.gen >/dev/null
    fi
fi

# locale -a lists generated locales as e.g. en_GB.utf8.
if ! locale -a | grep -qix "${LOCALE%.*}.utf8"; then
    log "generating locales"
    sudo locale-gen
fi

if localectl status | grep -q "LANG=$LOCALE"; then
    log "system locale is already $LOCALE"
else
    log "setting system locale to $LOCALE"
    sudo localectl set-locale "LANG=$LOCALE"
fi
