#!/usr/bin/env bash
# Check out the dotfiles' submodules (neovim config) into $HOME.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

GIT_DIR=$HOME/.dotfiles.git
[[ -d $GIT_DIR ]] || die "$GIT_DIR not found; clone the dotfiles as a bare repo first (see PLAN.md)"

log "updating dotfiles submodules"
git --git-dir="$GIT_DIR" --work-tree="$HOME" -C "$HOME" submodule update --init --recursive
