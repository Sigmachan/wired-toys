#!/usr/bin/env bash
#
# install.sh — source installer for Wired Toys.
#
# Installs the bundled app tree to /usr/share/wired-toys, a launcher to
# /usr/bin/wired-toys, plus the .desktop entry and icon. Idempotent.
#
#   ./install.sh            # system install (uses sudo for the copy steps)
#   PREFIX=~/.local ./install.sh   # user-local install, no sudo
#
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO/p3"
PREFIX="${PREFIX:-/usr}"
SHAREDIR="$PREFIX/share/wired-toys"
BINDIR="$PREFIX/bin"
APPDIR="$PREFIX/share/applications"
ICONDIR="$PREFIX/share/icons/hicolor/scalable/apps"

c_info() { printf '\e[0;36m[wired-toys]\e[m %s\n' "$1"; }
c_err()  { printf '\e[0;31m[error]\e[m %s\n' "$1" >&2; exit 1; }

# pick a privilege wrapper only when the target isn't writable
if [ -w "$(dirname "$SHAREDIR")" ]; then SUDO=""; else SUDO="sudo"; fi

[ -d "$SRC" ] || c_err "Source tree not found at $SRC"

# ---- runtime dependencies (Arch / CachyOS) ----------------------------------
if command -v pacman >/dev/null 2>&1; then
    c_info "Installing runtime dependencies via pacman…"
    sudo pacman -S --needed --noconfirm \
        python python-gobject gtk3 vte3 zenity polkit git python-requests \
        || c_err "Dependency installation failed"
else
    c_info "Non-pacman system — ensure present: python python-gobject gtk3 vte3 zenity polkit git python-requests"
fi

# ---- app tree ---------------------------------------------------------------
c_info "Installing application tree to $SHAREDIR…"
$SUDO rm -rf "$SHAREDIR"
$SUDO mkdir -p "$SHAREDIR"
$SUDO cp -a "$SRC/." "$SHAREDIR/"
$SUDO find "$SHAREDIR" -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null || true

# ---- launcher ---------------------------------------------------------------
c_info "Installing launcher to $BINDIR/wired-toys…"
$SUDO mkdir -p "$BINDIR"
$SUDO tee "$BINDIR/wired-toys" >/dev/null <<EOF
#!/bin/bash
# Wired Toys launcher
export WIRED_TOYS_PROCESS_NAME="wired-toys"
if [ \$# -gt 0 ]; then
    export EASY_CLI=1
fi
cd "$SHAREDIR"
exec /usr/bin/python3 linuxtoys.py "\$@"
EOF
$SUDO chmod 755 "$BINDIR/wired-toys"

# ---- desktop entry + icon ---------------------------------------------------
c_info "Installing desktop entry and icon…"
$SUDO mkdir -p "$APPDIR" "$ICONDIR"
$SUDO install -Dm644 "$REPO/resources/wired-toys.desktop" "$APPDIR/wired-toys.desktop"
if [ -f "$SRC/app/icons/linuxtoys.svg" ]; then
    $SUDO install -Dm644 "$SRC/app/icons/linuxtoys.svg" "$ICONDIR/wired-toys.svg"
fi
command -v gtk-update-icon-cache >/dev/null 2>&1 && \
    $SUDO gtk-update-icon-cache -qtf "$PREFIX/share/icons/hicolor" 2>/dev/null || true
command -v update-desktop-database >/dev/null 2>&1 && \
    $SUDO update-desktop-database "$APPDIR" 2>/dev/null || true

c_info "Done. Launch with: wired-toys   (or find 'Wired Toys' in your app menu)"
