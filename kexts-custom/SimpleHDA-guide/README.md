# Building SimpleHDA Yourself (macOS 26)

English | [简体中文](README_CN.md)

> [!NOTE]
> This repository contains no Apple binaries (`SimpleHDA.kext` build output, `AppleHDA` binaries or `AppleHDAHALPlugIn.bundle`). Build `SimpleHDA.kext` from the open-source [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA) and obtain Apple's audio components only from your own Apple Developer download or a macOS installer you legally own.

## Why

macOS 26 no longer ships the `AppleHDA` kernel driver. SimpleHDA is an open-source Lilu plugin that loads the AppleHDA stack in memory without modifying the sealed system volume, so AppleALC layouts (`alcid=XX`) keep working.

## 1. Get the Apple Components

1. From [Apple Developer Downloads](https://developer.apple.com/download/all/), download a macOS 15 (Sequoia) **Kernel Debug Kit**, or use a macOS 15 installer you own.
2. Following the SimpleHDA instructions, extract the AppleHDA family binaries (`IOHDAFamily`, `AppleHDAController`, `AppleHDAHardwareConfigDriver`, `DspFuncLib`, `AppleHDA`) and the Apple-signed `AppleHDAHALPlugIn.bundle`.

## 2. Build `SimpleHDA.kext`

```bash
git clone https://github.com/laobamac/SimpleHDA.git
cd SimpleHDA
# follow the upstream README to supply the Apple inputs and build
```

Copy `SimpleHDA.kext` to `EFI/OC/Kexts/`, after `Lilu.kext` and `AppleALC.kext` in `Kernel → Add`, and enable it.

## 3. Install `AppleHDAHALPlugIn.bundle`

Copy it to `/Library/Audio/Plug-Ins/HAL/` with owner `root:wheel` and mode `0755`, then reboot (or restart `coreaudiod`).

## OpenCore Checklist

- `Kernel → Quirks → DisableLinkeditJettison = true`
- `Lilu.kext` 1.7.2+ and `AppleALC.kext` 1.9.8+ load before `SimpleHDA.kext`
- `alcid=XX` in `boot-args` (`alcid=21` on the MECHREVO XingYao 14)
- To disable SimpleHDA without changing its kext entry, add `-shdaoff` to `boot-args`
