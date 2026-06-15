#!/bin/bash
# name: PerfMax
# version: 1.0
# description: AI-driven real-time OS performance optimizer — egui app + tray, NVML/sysinfo metrics, local LLM advisor
# icon: optimizer.svg
# compat: arch, cachy
# repo: https://github.com/Sigmachan/perfmax
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "PerfMax ships for Arch / CachyOS for now."
    exit 100
fi

sudo_rq
pkg_install git rust base-devel

prep_tmp
git clone --depth 1 https://github.com/Sigmachan/perfmax.git || fatal "Failed to clone perfmax"
( cd perfmax && ./install.sh ) || fatal "PerfMax build/install failed"

zeninf "PerfMax installed.\n\nLaunch it from your app menu, or run:  perfmax"
