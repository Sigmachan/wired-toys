#!/bin/bash
# name: System Maintenance
# version: 1.0
# description: One-stop maintenance — cache, orphans, keyrings, reinstall, journal & SSD trim
# icon: btassist.svg
# compat: arch, cachy
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "System Maintenance targets Arch / CachyOS systems only."
    exit 100
fi

_choices=$(zenity --list --checklist \
    --title="System Maintenance" \
    --width=620 --height=440 \
    --text="Select the maintenance tasks to run:" \
    --column="" --column="Task" --column="id" --hide-column=3 \
    TRUE  "Clean package cache (keep last 2 versions)"   cache \
    TRUE  "Remove orphaned packages"                      orphans \
    FALSE "Refresh pacman keyrings"                       keys \
    FALSE "Reinstall all native packages (repair)"        reinstall \
    TRUE  "Clear failed-download / partial packages"      partials \
    FALSE "Vacuum systemd journal to 200M"                journal \
    FALSE "TRIM all mounted SSDs"                          trim \
    2>/dev/null)

[ -n "$_choices" ] || { zeninf "Nothing selected."; exit 0; }

sudo_rq

IFS='|' read -ra _tasks <<< "$_choices"
for _t in "${_tasks[@]}"; do
    case "$_t" in
        cache)
            if command -v paccache &>/dev/null; then
                sudo paccache -rk2
                sudo paccache -ruk0
            else
                pkg_install pacman-contrib
                sudo paccache -rk2
            fi
            ;;
        orphans)
            orphans=$(pacman -Qtdq 2>/dev/null)
            # shellcheck disable=SC2086
            [ -n "$orphans" ] && sudo pacman -Rns --noconfirm $orphans || echo "[wired-toys] no orphans."
            ;;
        keys)
            sudo pacman -Sy --needed --noconfirm archlinux-keyring
            is_cachy && sudo pacman -Sy --needed --noconfirm cachyos-keyring
            ;;
        reinstall)
            mapfile -t _native < <(pacman -Qnq)
            # shellcheck disable=SC2086
            sudo pacman -S --noconfirm "${_native[@]}"
            ;;
        partials)
            sudo find /var/cache/pacman/pkg/ -iname "*.part" -delete 2>/dev/null
            sudo rm -f /var/lib/pacman/db.lck
            ;;
        journal)
            sudo journalctl --vacuum-size=200M
            ;;
        trim)
            sudo fstrim -av || true
            ;;
    esac
done

zeninf "$finishmsg"
