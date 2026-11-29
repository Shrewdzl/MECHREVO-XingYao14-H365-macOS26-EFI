# SimpleHDA & AppleHDAHALPlugIn Self-Build Guide (macOS 26 Tahoe)

English | [简体中文](README_CN.md)

> **Copyright & Licensing Notice**: This repository intentionally contains **zero Apple proprietary binaries** (`SimpleHDA.kext` compiled payload, `AppleHDA.kext` binaries, or `AppleHDAHALPlugIn.bundle`). Users must build `SimpleHDA.kext` locally from open-source `laobamac/SimpleHDA` and obtain Apple audio components exclusively from an official Apple Kernel Debug Kit (KDK) or macOS package downloaded through their own Apple Developer account.

## Why This Is Needed on macOS 26

Starting with macOS 26 (Tahoe), Apple removed legacy `AppleHDA` kernel drivers from the system image. `laobamac/SimpleHDA` is an open-source Lilu-based loader that restores the native AppleHDA audio stack in memory without modifying the sealed system volume or rebuilding AuxKC, allowing standard `AppleALC.kext` layout injection (`alcid=XX`) to continue working.

## Step 1: Obtain Official Apple KDK / macOS 15 Audio Components

1. Sign in to [Apple Developer Downloads](https://developer.apple.com/download/all/) and download a macOS 15 (Sequoia) **Kernel Debug Kit (KDK)** (or extract from an official macOS 15 installer you legally possess).
2. Follow the exact extraction instructions in `laobamac/SimpleHDA` to locate:
   - The `AppleHDA` family Mach-O binaries from the KDK (`IOHDAFamily`, `AppleHDAController`, `AppleHDAHardwareConfigDriver`, `DspFuncLib`, `AppleHDA`).
   - Apple-signed `AppleHDAHALPlugIn.bundle` (for `/Library/Audio/Plug-Ins/HAL/`).

## Step 2: Build `SimpleHDA.kext` Locally from Source

```bash
git clone https://github.com/laobamac/SimpleHDA.git
cd SimpleHDA
# Follow the upstream README to supply your legally obtained Apple KDK / AppleHDA inputs
# and compile SimpleHDA.kext locally.
```

Copy your locally built `SimpleHDA.kext` into `EFI/OC/Kexts/` and ensure `SimpleHDA.kext` is placed after `Lilu.kext` and `AppleALC.kext` in `EFI/OC/config.plist -> Kernel -> Add`.

## Step 3: Install `AppleHDAHALPlugIn.bundle`

Install your legally extracted, Apple-signed `AppleHDAHALPlugIn.bundle` into `/Library/Audio/Plug-Ins/HAL/` with root ownership (`root:wheel`, `0755`), then restart `coreaudiod` or reboot.

## OpenCore Prerequisites & Emergency Toggle

Verify the following settings in `EFI/OC/config.plist`:
- `Kernel -> Quirks -> DisableLinkeditJettison = true`
- `Lilu.kext` (1.7.2+) and `AppleALC.kext` (1.9.8+) enabled before `SimpleHDA.kext`
- `alcid=XX` in `boot-args` (e.g., `alcid=21` for MECHREVO Xingyao ALC256 `1D05:E004`)
- **Emergency disable flag**: Add `-shdaoff` to `boot-args` if you ever need to disable `SimpleHDA` at boot without modifying `config.plist`.
