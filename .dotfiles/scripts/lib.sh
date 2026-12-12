# Shared helpers for bootstrap.sh and scripts/*.sh.

# Always derived from this file's location; an inherited $DOTFILES is ignored.
DOTFILES=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m==> warning:\033[0m %s\n' "$*" >&2; }
die() {
    printf '\033[1;31m==> error:\033[0m %s\n' "$*" >&2
    exit 1
}

read_pkg_list() {
    sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"
}

# Install every package in a list file that isn't installed yet.
install_pkg_list() {
    local list=$1 pkgs
    [[ -f $list ]] || die "package list not found: $list"
    mapfile -t pkgs < <(read_pkg_list "$list")
    [[ ${#pkgs[@]} -gt 0 ]] || {
        log "no packages in ${list#"$DOTFILES"/}"
        return 0
    }
    log "installing packages from ${list#"$DOTFILES"/}"
    sudo pacman -S --needed --noconfirm "${pkgs[@]}"
}

# Copy system/<path> to /<path>, owned by root
install_etc() {
    local rel=$1 mode=${2:-0644}
    local src="$DOTFILES/system/$rel" dst="/$rel"
    [[ -f $src ]] || die "missing $src"
    if sudo test -f "$dst"; then
        if sudo cmp -s "$src" "$dst"; then
            log "$dst is up to date"
            return 1
        fi
        log "updating $dst:"
        sudo diff -u "$dst" "$src" || true
    else
        log "installing $dst"
    fi
    sudo install -D -o root -g root -m "$mode" "$src" "$dst"
    return 0
}
