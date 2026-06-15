#!/bin/bash
# name: KMS-HDR
# version: 1.0
# description: HDR & wide-colour for KMS displays — direct-KMS injector + GTK calibration wizard + COSMIC panel
# icon: nvidia.svg
# compat: arch, cachy
# reboot: no
# repo: https://github.com/Sigmachan/kms-hdr
# revert: no

# --- Start of the script code ---
source "$SCRIPT_DIR/libs/linuxtoys.lib"
_lang_

if ! is_arch && ! is_cachy; then
    zenwrn "KMS-HDR currently ships for Arch / CachyOS."
    exit 100
fi

sudo_rq
pkg_install git base-devel rust libdrm gtk4 polkit

prep_tmp

# core injector + shared Rust crates + calibration wizard
git clone --depth 1 https://github.com/Sigmachan/kms-hdr.git || fatal "Failed to clone kms-hdr"
( cd kms-hdr && make && sudo make install ) || fatal "kms-hdr build/install failed"

# optional COSMIC settings panel
if zenity --question --width=460 --height=200 \
    --text="Also install the COSMIC settings panel (kms-hdr-panel)?" 2>/dev/null; then
    git clone --depth 1 https://github.com/Sigmachan/kms-hdr-panel.git || fatal "Failed to clone kms-hdr-panel"
    ( cd kms-hdr-panel && cargo build --release && sudo install -Dm755 target/release/kms-hdr-panel /usr/bin/kms-hdr-panel ) \
        || fatal "kms-hdr-panel build/install failed"
    # desktop entry if the repo ships one
    [ -f kms-hdr-panel/data/kms-hdr-panel.desktop ] && \
        sudo install -Dm644 kms-hdr-panel/data/*.desktop /usr/share/applications/ 2>/dev/null || true
fi

zeninf "KMS-HDR installed.\n\nEnable HDR:        kms-hdr\nCalibration:       kms-hdr --calibrate\nCOSMIC panel:      kms-hdr-panel"
