#!/bin/bash
# name: Fastest Mirrors
# version: 1.0
# description: Rank and refresh the fastest package mirrors for your location
# icon: topgrade.svg
# compat: arch, cachy
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Fastest Mirrors targets Arch / CachyOS systems only."
    exit 100
fi

sudo_rq

_ran=0

# CachyOS: rank both the CachyOS and Arch mirrorlists with the native tool
if is_cachy && command -v cachyos-rate-mirrors &>/dev/null; then
    sudo cachyos-rate-mirrors && _ran=1
fi

# rate-mirrors (fast, AUR/chaotic friendly) for the Arch list
if [ "$_ran" -eq 0 ] && command -v rate-mirrors &>/dev/null; then
    sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
    sudo sh -c 'rate-mirrors --allow-root --disable-comments arch > /etc/pacman.d/mirrorlist' && _ran=1
fi

# reflector fallback
if [ "$_ran" -eq 0 ]; then
    pkg_install reflector
    sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
    sudo reflector --latest 20 --sort rate --protocol https --save /etc/pacman.d/mirrorlist && _ran=1
fi

# also rank the Chaotic-AUR mirrorlist when present
if pacman -Slq chaotic-aur &>/dev/null && command -v rate-mirrors &>/dev/null; then
    sudo sh -c 'rate-mirrors --allow-root --disable-comments chaotic-aur > /etc/pacman.d/chaotic-mirrorlist' 2>/dev/null || true
fi

sudo pacman -Syy 2>/dev/null || true

[ "$_ran" -eq 1 ] && zeninf "$finishmsg" || zenwrn "Could not rank mirrors — no ranking tool available."
