#!/bin/bash
# name: Chaotic-AUR
# version: 1.0
# description: Enable the Chaotic-AUR prebuilt repository (no compiling for AUR packages)
# icon: aur.svg
# compat: arch, cachy
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Chaotic-AUR targets Arch / CachyOS systems only."
    exit 100
fi

if pacman -Slq chaotic-aur &>/dev/null; then
    zeninf "Chaotic-AUR is already enabled."
    exit 0
fi

sudo_rq
chaotic_aur_lib
sudo pacman -Sy 2>/dev/null || true

zeninf "$finishmsg"
