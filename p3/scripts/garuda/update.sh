#!/bin/bash
# name: Wired Update
# version: 1.0
# description: Robust full update — keyrings, fastest mirrors, pre-update snapshot, upgrade & cleanup
# icon: archup.svg
# compat: arch, cachy
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Wired Update targets Arch / CachyOS systems only."
    exit 100
fi

sudo_rq

# 1. clear a stale pacman lock left by a crashed transaction
if [ -f /var/lib/pacman/db.lck ] && ! fuser /var/lib/pacman/db.lck &>/dev/null; then
    sudo rm -f /var/lib/pacman/db.lck
fi

# 2. refresh keyrings first so signature checks never wedge the upgrade
sudo pacman -Sy --needed --noconfirm archlinux-keyring || true
if is_cachy; then
    sudo pacman -Sy --needed --noconfirm cachyos-keyring || true
fi
if pacman -Slq chaotic-aur &>/dev/null; then
    sudo pacman -Sy --needed --noconfirm chaotic-keyring chaotic-mirrorlist || true
fi

# 3. pre-update Btrfs snapshot (the Garuda safety net) when Snapper is configured
if command -v snapper &>/dev/null && sudo snapper -c root list &>/dev/null; then
    if sudo snapper -c root create -d "wired-update pre-upgrade" -t single &>/dev/null; then
        echo "[wired-toys] pre-update snapshot created."
    fi
fi

# 4. rank the fastest mirrors before pulling packages
if is_cachy && command -v cachyos-rate-mirrors &>/dev/null; then
    sudo cachyos-rate-mirrors || true
elif command -v rate-mirrors &>/dev/null; then
    sudo sh -c 'rate-mirrors --allow-root --disable-comments arch > /etc/pacman.d/mirrorlist' || true
elif command -v reflector &>/dev/null; then
    sudo reflector --latest 20 --sort rate --protocol https --save /etc/pacman.d/mirrorlist || true
fi

# 5. full system upgrade — prefer an AUR helper so the AUR stays in sync too
if command -v paru &>/dev/null; then
    paru -Syu --noconfirm
elif command -v yay &>/dev/null; then
    yay -Syu --noconfirm
else
    sudo pacman -Syu --noconfirm
fi

# 6. drop orphaned dependencies
orphans=$(pacman -Qtdq 2>/dev/null)
if [ -n "$orphans" ]; then
    # shellcheck disable=SC2086
    sudo pacman -Rns --noconfirm $orphans || true
fi

# 7. surface pending .pacnew files instead of silently leaving config drift
pacnew=$(sudo find /etc -name '*.pacnew' 2>/dev/null)
if [ -n "$pacnew" ]; then
    zenwrn "Configuration updates are pending review:\n\n${pacnew}\n\nMerge them with:\n  sudo DIFFPROG=meld pacdiff"
fi

zeninf "$finishmsg"
