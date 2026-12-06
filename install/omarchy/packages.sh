#!/usr/bin/env bash
set -euo pipefail
source "$REPO/install/lib.sh"

# omarchy ships yay, which covers both the official repos and the AUR
mapfile -t pkgs < <(grep -Ev '^\s*(#|$)' "$REPO/install/omarchy/packages.txt")

# --needed only matches exact names; pacman -T also counts providers
# (e.g. mise-bin provides mise), so a variant omarchy already ships
# isn't replaced by a conflicting package
mapfile -t missing < <(pacman -T "${pkgs[@]}" || true)

if ((${#missing[@]})); then
    log "yay -S ${#missing[@]} packages: ${missing[*]}"
    yay -S --needed --noconfirm "${missing[@]}"
else
    log "all ${#pkgs[@]} packages already installed"
fi

# Arch has no cron by default; taskwarrior's sync job needs it
systemctl is-enabled --quiet cronie || sudo systemctl enable --now cronie
