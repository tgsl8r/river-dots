#!/usr/bin/env bash
# foot in server mode: enable the packaged socket unit so footclient windows share
# one server. The socket starts with graphical-session.target, which the sway
# session must start
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

command -v foot >/dev/null || die "foot is not installed (it is in packages/wayland.txt)"

# foot.ini includes ~/.local/state/theme/foot.ini and refuses to start without it.
[[ -x $HOME/.local/bin/theme ]] || die "$HOME/.local/bin/theme missing (check out the dotfiles first)"
"$HOME/.local/bin/theme" apply
log "colour theme: $("$HOME/.local/bin/theme")"

if systemctl --user is-enabled --quiet foot-server.socket; then
    log "foot-server.socket is already enabled"
else
    log "enabling foot-server.socket (user unit)"
    systemctl --user enable foot-server.socket
fi
