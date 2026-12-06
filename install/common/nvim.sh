#!/usr/bin/env bash
# Neovim plugins: install missing ones and check every plugin out at the commit in
# lazy-lock.json. Plugin dirs left by another config (omarchy ships LazyVim) may
# sit on other commits; blink.cmp then isn't on a release tag and can't download
# its prebuilt fuzzy library.
set -euo pipefail
source "$REPO/install/lib.sh"

if ! command -v nvim &>/dev/null; then
    warn "nvim not found, skipping plugin restore"
    exit 0
fi

log "restoring nvim plugins from lazy-lock.json"
nvim --headless "+Lazy! restore" +qa
