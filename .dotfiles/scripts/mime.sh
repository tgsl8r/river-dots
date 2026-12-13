#!/usr/bin/env bash
# Default applications (written to ~/.config/mimeapps.list by xdg-mime).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v xdg-mime >/dev/null || die "xdg-mime is not installed (xdg-utils, in packages/wayland.txt)"

# mime type -> desktop file
BROWSER=org.qutebrowser.qutebrowser.desktop
IMAGES=imv.desktop
VIDEO=mpv.desktop
DEFAULTS=(
    "application/pdf org.pwmt.zathura.desktop"
    "application/epub+zip org.pwmt.zathura.desktop"
    "x-scheme-handler/http $BROWSER"
    "x-scheme-handler/https $BROWSER"
    "text/html $BROWSER"
    "application/xhtml+xml $BROWSER"
    "image/png $IMAGES"
    "image/jpeg $IMAGES"
    "image/gif $IMAGES"
    "image/webp $IMAGES"
    "image/bmp $IMAGES"
    "image/tiff $IMAGES"
    "video/mp4 $VIDEO"
    "video/x-matroska $VIDEO"
    "video/webm $VIDEO"
    "video/quicktime $VIDEO"
    "video/x-msvideo $VIDEO"
    "video/mpeg $VIDEO"
    "video/ogg $VIDEO"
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
