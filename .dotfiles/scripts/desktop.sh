#!/usr/bin/env bash
# Desktop basics: standard user folders and the GTK cursor.
# (Light/dark for GTK is set by ~/.local/bin/theme.)
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CURSOR=Adwaita
CURSOR_SIZE=24   # keep in step with `seat * xcursor_theme` in ~/.config/sway/config.d/input

# ~/Downloads, ~/Pictures, ... and ~/.config/user-dirs.dirs
command -v xdg-user-dirs-update >/dev/null || die "xdg-user-dirs is not installed (packages/wayland.txt)"
log "creating XDG user directories"
xdg-user-dirs-update

command -v gsettings >/dev/null || die "gsettings is not installed (glib2)"
set_gsetting() {
    local key=$1 value=$2
    if [[ $(gsettings get org.gnome.desktop.interface "$key") == "$value" || $(gsettings get org.gnome.desktop.interface "$key") == "'$value'" ]]; then
        log "gsettings $key: $value (already set)"
    else
        log "gsettings $key: $value"
        gsettings set org.gnome.desktop.interface "$key" "$value"
    fi
}
set_gsetting cursor-theme "$CURSOR"
set_gsetting cursor-size "$CURSOR_SIZE"
