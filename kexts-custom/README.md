# Custom & Patched Kexts (Source & Diffs Only)

English | [简体中文](README_CN.md)

This directory contains **pure source code, clean upstream diff patches, build scripts, and compliance guides** for Strix Point macOS 26 (Tahoe) kernel extensions.

**Zero proprietary binaries or firmware blobs** are redistributed here: no prebuilt `.kext` binaries, no Apple `SimpleHDA` / `AppleHDAHALPlugIn.bundle` binaries, and no Intel/AMD closed-source firmware blobs.

| Directory | Type | Upstream Base / Commit | License | Purpose |
|---|---|---|---|---|
| `ItlXhciKick/` | Original source | Self-authored | Project default | AMD xHCI 1 ms transfer event drain (eliminates ~2 s USB HID lag) |
| `PhxSleepPolicy/` | Original source | Self-authored | Project default | Forces S4 hibernation on Modern Standby-only Phoenix/Strix Point laptops |
| `AppleALC-1D05E004/` | Unified diff patch | `acidanthera/AppleALC` @ `c44a22f` | BSD-3-Clause | Realtek ALC256 (`1D05:E004`) layout 21 speaker + internal microphone support |
| `ForbiddenItlwm-r149/` | Unified diff patch | `retropineaple/ForbiddenItlwm` `v0.6.0-beta.4` @ `938a8d9` | GPL-2.0 | macOS 26 native Intel Wi-Fi + bidirectional AWDL AirDrop (`ForbiddenItlwm` + `BTLEAdvFixup`) |
| `IntelBluetoothFirmware-r128/` | Unified diff patch | `lshbluesky/IntelBluetoothFirmware` @ `8190bcc` | GPL-3.0 | Intel AX210 Bluetooth S4 hibernation resume stability fix |
| `SimpleHDA-guide/` | Build guide only | `laobamac/SimpleHDA` + user Apple KDK | Guide only | Legal local self-build instructions for `SimpleHDA.kext` & `AppleHDAHALPlugIn.bundle` |
