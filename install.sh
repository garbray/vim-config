#!/usr/bin/env bash
# Usage: ./install.sh [all|packages|link|setup|<step> [args]]
#
#   packages  OS packages (Homebrew on macOS, yay on omarchy, apt + Homebrew on ubuntu)
#   link      stow dotfiles/common + dotfiles/<os> into $HOME
#   setup     every step below: mise, shell, git, taskwarrior, nvim
#   all       packages, link, setup, in that order (default)
#   <step>    one setup step, e.g. `git` or `git --check` (install/common/<step>.sh)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO
source "$REPO/install/lib.sh"

if [[ $EUID -eq 0 ]]; then
    warn "run as your user, not root/sudo (installs into \$HOME; scripts sudo when needed)"
    exit 1
fi

OS="$(detect_os)"
if [[ "$OS" == unsupported ]]; then
    # shellcheck disable=SC1091
    warn "only macOS, omarchy and ubuntu are supported ($(uname -s), $(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-}"))"
    exit 1
fi
log "detected $OS"

packages() {
    bash "$REPO/install/$OS/packages.sh"
}

link() {
    local backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    local pkgs=(common)
    [[ -d "$REPO/dotfiles/$OS" ]] && pkgs+=("$OS")

    # stow folds missing dirs into a single symlink; these must stay real dirs
    mkdir -p "$HOME/.config" "$HOME/.local/bin"
    for pkg in "${pkgs[@]}"; do
        backup_conflicts "$REPO/dotfiles/$pkg" "$backup"
    done
    log "linking ${pkgs[*]}"
    stow --restow -d "$REPO/dotfiles" -t "$HOME" "${pkgs[@]}"
}

setup() {
    for step in mise shell git taskwarrior nvim; do
        bash "$REPO/install/common/$step.sh"
    done
}

case "${1:-all}" in
    packages) packages ;;
    link) link ;;
    setup) setup ;;
    all) packages && link && setup ;;
    mise | shell | git | taskwarrior | nvim) bash "$REPO/install/common/$1.sh" "${@:2}" ;;
    *) sed -n '2,8p' "$0"; exit 1 ;;
esac

log "done"
