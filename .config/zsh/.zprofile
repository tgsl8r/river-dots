# Login shells only.

# Start sway when logging in on tty1.
# Remove this block if a display manager is installed: it starts sway itself.
# sway's output goes to the user journal: journalctl --user -t sway
if [[ -z $WAYLAND_DISPLAY && ${XDG_VTNR-} == 1 ]] && command -v sway >/dev/null; then
    export XDG_SESSION_TYPE=wayland XDG_SESSION_DESKTOP=sway XDG_CURRENT_DESKTOP=sway
    exec systemd-cat --identifier=sway sway
fi
