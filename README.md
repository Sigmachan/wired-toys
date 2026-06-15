<div align="center">

# Wired Toys

**One-click drivers, system maintenance, and gaming tooling for Arch & CachyOS.**

A GTK toolbox that brings Garuda-grade maintenance and Sigmachan's own COSMIC / HDR / gaming
stack to any Arch-based system — bundled, version-controlled, and offline-first.

</div>

---

## What it is

Wired Toys is a fork of [LinuxToys](https://github.com/psygreg/linuxtoys) (by Victor
"psygreg" Gregory) retargeted at the **Arch / CachyOS** desktop and extended with two new
classes of tooling that the upstream doesn't ship:

- **Garuda-style maintenance & recovery** — the robust-update, Btrfs-snapshot rollback and
  one-stop maintenance flow that make Garuda Linux pleasant to live on, ported as standalone
  toys with no Garuda packages required.
- **Sigmachan's own stack** — the HDR, gaming and telemetry tools built across the
  [kms-hdr](https://github.com/Sigmachan/kms-hdr),
  [gamescope fork](https://github.com/Sigmachan/gamescope) and
  [perfmax](https://github.com/Sigmachan/perfmax) projects, wired up as one-click installers.

Each "toy" is a self-contained, auditable shell script with a metadata header. The app
discovers them from the **bundled** tree — it does not phone home, and it works with the
network off. (Live updates from our own repo are opt-in: `WIRED_TOYS_REMOTE_SCRIPTS=1`.)

## Toys added on top of LinuxToys

### 🛠 Maintenance (`scripts/garuda/`)
| Toy | What it does |
|-----|--------------|
| **Wired Update** | Robust full upgrade: clears stale `db.lck`, refreshes keyrings, ranks the fastest mirrors, takes a pre-update **Btrfs snapshot**, upgrades (AUR-aware), removes orphans, and flags `.pacnew` drift. |
| **Btrfs Snapshots** | Installs & configures Snapper + snap-pac + Btrfs Assistant, with **boot-menu rollback** via grub-btrfs *or* limine-snapper-sync (auto-detected). |
| **System Maintenance** | Checklist: clean package cache, drop orphans, refresh keyrings, repair-reinstall native packages, clear partials, vacuum the journal, TRIM SSDs. |
| **Fastest Mirrors** | Ranks the Arch + CachyOS + Chaotic-AUR mirrorlists (`cachyos-rate-mirrors` → `rate-mirrors` → `reflector`). |
| **Chaotic-AUR** | Enables the Chaotic-AUR prebuilt repository in one click. |

### 🎮 Drivers (`scripts/drivers/`)
| Toy | What it does |
|-----|--------------|
| **Auto Driver Detect** | An mhwd-style autodetect for Arch/CachyOS — scans `lspci`/`lsusb`, recommends and installs the right GPU drivers (NVIDIA `nvidia-open-dkms` incl. Blackwell, AMD RADV, Intel ANV — all with 32-bit Vulkan) plus DKMS Wi-Fi drivers for common Realtek/Broadcom chipsets. |

### ⚡ Sigmachan stack (`scripts/sigmachan/`)
| Toy | Source |
|-----|--------|
| **KMS-HDR** | HDR & wide-colour direct-KMS injector + GTK calibration wizard + COSMIC panel — [Sigmachan/kms-hdr](https://github.com/Sigmachan/kms-hdr) |
| **Wayscope** | gamescope fork with NVIDIA/Blackwell fixes + gamescope-plus picks — [Sigmachan/gamescope](https://github.com/Sigmachan/gamescope) |
| **VRAM Monitor** | Native COSMIC applet: VRAM / AI-model / KV-cache telemetry + inference mode switch — [Sigmachan/cosmic-applet-vrammon](https://github.com/Sigmachan/cosmic-applet-vrammon) |
| **PerfMax** | AI-driven real-time OS performance optimizer — [Sigmachan/perfmax](https://github.com/Sigmachan/perfmax) |

…on top of the 240+ toys inherited from LinuxToys (apps, dev tools, gaming launchers, etc.).

## Install

```bash
git clone https://github.com/Sigmachan/wired-toys.git
cd wired-toys
./install.sh            # system-wide (uses sudo for the copy steps)
# or, user-local, no sudo:
PREFIX=~/.local ./install.sh
```

Then launch `wired-toys` (or find **Wired Toys** in your application menu).
CLI mode: `wired-toys <script-name>`.

### Runtime dependencies
`python` · `python-gobject` · `gtk3` · `vte3` · `zenity` · `polkit` · `git` · `python-requests`
(installed automatically on pacman systems).

## Design notes

- **Offline-first / no phone-home.** Toys are served from the bundled, git-tracked tree.
  The upstream's auto-fetch-from-GitHub behaviour is disabled by default and repointed at
  our own repo when explicitly enabled.
- **Auditable.** Every toy is a plain shell script with a readable metadata header
  (`name`, `compat`, `reboot`, `repo`, `revert`). No opaque binaries.
- **Transactional.** Toys use the framework's `prep_edit`/`prep_create`/`prep_rm` helpers,
  which back up touched files so changes are revertible.

## Credits

Built on **[LinuxToys](https://github.com/psygreg/linuxtoys)** by Victor "psygreg" Gregory
(GPL-3.0). Wired Toys is a downstream fork — the maintenance, driver-autodetect and
Sigmachan-stack toys, the Arch/CachyOS retargeting and the offline-first changes are by
**Sigmachan**.

## License

GPL-3.0, same as the upstream. See [LICENSE](LICENSE).
