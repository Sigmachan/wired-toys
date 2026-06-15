#!/bin/bash
# name: Wayscope
# version: 1.0
# description: Sigmachan's gamescope fork — NVIDIA/Blackwell fixes + gamescope-plus picks, with the wayscope launcher
# icon: gaming.svg
# compat: arch, cachy
# repo: https://github.com/Sigmachan/gamescope
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "Wayscope builds from source on Arch / CachyOS."
    exit 100
fi

sudo_rq

# runtime + build dependencies (lifted from the wayscope PKGBUILD)
pkg_install \
    libcap libdrm libinput libxcb libxcomposite libxcursor libxdamage \
    libxext libxkbcommon libxmu libxrender libxres libxtst libxxf86vm \
    pixman seatd vulkan-icd-loader wayland xcb-util-errors xcb-util-wm \
    xorg-xwayland pipewire libavif libdecor glm stb sdl2 \
    git meson ninja cmake glslang vulkan-headers wayland-protocols \
    benchmark hwdata

prep_tmp
git clone --depth 1 --branch gamescope-plus-nvidia --recurse-submodules \
    https://github.com/Sigmachan/gamescope.git wayscope || fatal "Failed to clone wayscope"

( cd wayscope && ./install.sh ) || fatal "Wayscope build/install failed"

zeninf "Wayscope installed.\n\nLaunch a game nested:\n  wayscope -W 3840 -H 2160 -- %command%\n\nWrapper alias 'gamescope-launch' is also installed."
