#!/bin/bash
# name: Auto Driver Detect
# version: 1.0
# description: Scan your hardware and install the recommended GPU & Wi-Fi drivers
# icon: device.svg
# compat: arch, cachy
# reboot: yes
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Auto Driver Detect targets Arch / CachyOS systems only.\nUse the per-vendor driver toys on other distros."
    exit 100
fi

# Build a checklist of detected hardware with a recommended package set per item.
# Format per row:  PRESELECT  "Human label"  packages-id
_rows=()

# ---- GPU ----
if is_nvidia; then
    # nvidia-open-dkms covers Turing (RTX 20xx) and newer, including Blackwell (RTX 50xx).
    _rows+=(TRUE "NVIDIA GPU → nvidia-open-dkms + 32-bit Vulkan" "nvidia")
fi
if is_amd; then
    _rows+=(TRUE "AMD GPU → Mesa + RADV Vulkan (+ 32-bit)" "amd")
fi
if is_intel; then
    _rows+=(TRUE "Intel GPU → Mesa + ANV Vulkan + media driver" "intel")
fi

# ---- Wi-Fi / network (common DKMS-only chipsets) ----
_lspci_net=$(lspci -nn 2>/dev/null | grep -iE 'network|wireless|ethernet')
if echo "$_lspci_net" | grep -qiE 'RTL8821CE|8821ce'; then
    _rows+=(TRUE "Realtek RTL8821CE Wi-Fi → rtl8821ce-dkms" "rtl8821ce")
fi
if echo "$_lspci_net" | grep -qiE 'RTL8822|88x2bu|8812bu'; then
    _rows+=(TRUE "Realtek 88x2bu USB Wi-Fi → rtl88x2bu-dkms" "rtl88x2bu")
fi
if lsusb 2>/dev/null | grep -qiE 'Broadcom' || echo "$_lspci_net" | grep -qiE 'BCM43'; then
    _rows+=(TRUE "Broadcom Wi-Fi → broadcom-wl-dkms" "broadcom")
fi

if [ ${#_rows[@]} -eq 0 ]; then
    zeninf "No devices needing extra drivers were detected.\nYour in-kernel drivers should be sufficient."
    exit 0
fi

_choices=$(zenity --list --checklist \
    --title="Auto Driver Detect" \
    --width=640 --height=420 \
    --text="Detected hardware. Selected items will be installed:" \
    --column="" --column="Device → recommended driver" --column="id" --hide-column=3 \
    "${_rows[@]}" 2>/dev/null)

[ -n "$_choices" ] || { zeninf "Nothing selected."; exit 0; }

sudo_rq
pkg_install linux-headers

IFS='|' read -ra _sel <<< "$_choices"
for _id in "${_sel[@]}"; do
    case "$_id" in
        nvidia)
            multilib_chk
            pkg_install nvidia-open-dkms nvidia-utils lib32-nvidia-utils egl-wayland libva-nvidia-driver
            # ensure KMS modeset for a clean Wayland boot
            if ! grep -q 'nvidia_drm.modeset=1' /etc/default/grub 2>/dev/null; then
                echo "options nvidia_drm modeset=1 fbdev=1" | sudo tee /etc/modprobe.d/nvidia-wt.conf >/dev/null
            fi
            ;;
        amd)
            multilib_chk
            pkg_install mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon libva-mesa-driver vulkan-icd-loader lib32-vulkan-icd-loader
            ;;
        intel)
            multilib_chk
            pkg_install mesa lib32-mesa vulkan-intel lib32-vulkan-intel intel-media-driver
            ;;
        rtl8821ce)
            pkg_install rtl8821ce-dkms-git || pkg_install rtl8821ce-dkms
            ;;
        rtl88x2bu)
            pkg_install rtl88x2bu-dkms-git || pkg_install rtl88x2bu-dkms
            ;;
        broadcom)
            pkg_install broadcom-wl-dkms
            ;;
    esac
done

zeninf "Drivers installed. A reboot is recommended to load the new kernel modules."
