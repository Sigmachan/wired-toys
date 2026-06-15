#!/bin/bash
# name: VRAM Monitor (COSMIC)
# version: 1.0
# description: Native COSMIC panel applet — VRAM / AI model / KV-cache telemetry + one-click inference mode switch
# icon: cpu-x.png
# compat: arch, cachy
# repo: https://github.com/Sigmachan/cosmic-applet-vrammon
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "The VRAM Monitor is a COSMIC applet — Arch / CachyOS for now."
    exit 100
fi

sudo_rq
pkg_install git rust libxkbcommon

prep_tmp
git clone --depth 1 https://github.com/Sigmachan/cosmic-applet-vrammon.git || fatal "Failed to clone cosmic-applet-vrammon"
( cd cosmic-applet-vrammon && ./install.sh ) || fatal "VRAM Monitor build/install failed"

zeninf "VRAM Monitor installed.\n\nAdd it via:  COSMIC Settings → Panel → Add applet → \"VRAM Monitor\""
