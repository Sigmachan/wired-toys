#!/bin/bash
# name: Btrfs Snapshots
# version: 1.0
# description: Set up Snapper + snap-pac + Btrfs Assistant + boot-menu snapshots (Garuda-style rollback)
# icon: grubtrfs.svg
# compat: arch, cachy
# reboot: no
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Btrfs Snapshots targets Arch / CachyOS systems only."
    exit 100
fi

# only meaningful on a Btrfs root
_rootfs=$(findmnt -no FSTYPE / 2>/dev/null)
if [ "$_rootfs" != "btrfs" ]; then
    zenwrn "Your root filesystem is '$_rootfs', not Btrfs.\nSnapshot rollback needs a Btrfs root."
    exit 100
fi

zenity --question --width=480 --height=240 \
    --text="Install and configure automatic Btrfs snapshots?\n\nThis sets up Snapper, snapshots on every pacman transaction (snap-pac), the Btrfs Assistant GUI, and boot-menu entries to roll back to any snapshot." \
    2>/dev/null || { zeninf "Cancelled."; exit 0; }

sudo_rq

pkg_install snapper snap-pac btrfs-assistant inotify-tools

# create the root config if Snapper has not claimed it yet
if ! sudo snapper -c root list &>/dev/null; then
    # snapper refuses to create over an existing /.snapshots subvolume; clear it first
    if [ -d /.snapshots ]; then
        sudo umount /.snapshots 2>/dev/null || true
        sudo rm -rf /.snapshots
    fi
    sudo snapper -c root create-config /
fi

# sane retention defaults
sudo snapper -c root set-config \
    TIMELINE_CREATE=yes TIMELINE_CLEANUP=yes \
    TIMELINE_LIMIT_HOURLY=5 TIMELINE_LIMIT_DAILY=7 \
    TIMELINE_LIMIT_WEEKLY=0 TIMELINE_LIMIT_MONTHLY=0 TIMELINE_LIMIT_YEARLY=0 \
    NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=10 2>/dev/null || true

# let the local wheel user browse/manage snapshots without sudo
sudo snapper -c root set-config "ALLOW_USERS=$USER" SYNC_ACL=yes 2>/dev/null || true

sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer 2>/dev/null || true

# wire snapshots into the boot menu for true rollback
_bootmsg=""
if command -v grub-mkconfig &>/dev/null && [ -d /boot/grub ]; then
    pkg_install grub-btrfs
    sudo systemctl enable --now grub-btrfsd 2>/dev/null || true
    sudo grub-mkconfig -o /boot/grub/grub.cfg 2>/dev/null || true
    _bootmsg="GRUB snapshot submenu enabled (grub-btrfs)."
elif command -v limine &>/dev/null || [ -f /etc/default/limine ]; then
    pkg_install limine-snapper-sync limine-mkinitcpio-hook
    sudo systemctl enable --now limine-snapper-sync.service 2>/dev/null || true
    _bootmsg="Limine snapshot sync enabled."
else
    _bootmsg="Snapshots are active. Your bootloader was not recognised for boot-menu rollback — use Btrfs Assistant to restore."
fi

# take a first reference snapshot
sudo snapper -c root create -d "wired-toys: snapper configured" -t single &>/dev/null || true

zeninf "Btrfs snapshots are configured.\n\n${_bootmsg}\n\nManage snapshots from the 'Btrfs Assistant' app."
