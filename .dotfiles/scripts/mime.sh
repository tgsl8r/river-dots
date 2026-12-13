#!/usr/bin/env bash
# Default applications (written to ~/.config/mimeapps.list by xdg-mime).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v xdg-mime >/dev/null || die "xdg-mime is not installed (xdg-utils, in packages/wayland.txt)"

# mime type -> desktop file
DEFAULTS=(
    "application/pdf org.pwmt.zathura.desktop"
    "application/epub+zip org.pwmt.zathura.desktop"
)

for entry in "${DEFAULTS[@]}"; do
    read -r type app <<<"$entry"
    if [[ $(xdg-mime query default "$type") == "$app" ]]; then
        log "$type: $app (already default)"
    else
        log "$type: setting default to $app"
        xdg-mime default "$app" "$type"
    fi
done
