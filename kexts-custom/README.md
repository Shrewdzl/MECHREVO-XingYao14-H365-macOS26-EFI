# Custom and Patched Kexts

English | [简体中文](README_CN.md)

Source code and patches for the kexts this EFI needs beyond the standard upstream set. No prebuilt kexts, Apple binaries or firmware are stored here; the release EFI contains the built kexts.

| Directory | Type | Upstream base | License | Purpose |
|---|---|---|---|---|
| [`ItlXhciKick/`](ItlXhciKick/README.md) | Original | — | Project default | Drains AMD xHCI event rings every 1 ms; fixes ~2 s USB mouse/keyboard stalls |
| [`PhxSleepPolicy/`](PhxSleepPolicy/README.md) | Original | — | Project default | Forces S4 hibernation on Modern-Standby-only laptops |
| [`AppleALC-1D05E004/`](AppleALC-1D05E004/README.md) | Patch | `acidanthera/AppleALC` @ `c44a22f` | BSD-3-Clause | ALC256 (`1D05:E004`) layout 21: speakers and internal microphone |
| [`ForbiddenItlwm-r149/`](ForbiddenItlwm-r149/README.md) | Patch | `retropineaple/ForbiddenItlwm` `v0.7.0-beta.3` @ `5271d05` | GPL-2.0 | Intel Wi-Fi (WPA3), two-way AirDrop, wireless Instant Hotspot, and S4 sleep timer guard (`ForbiddenItlwm` + `BTLEAdvFixup 0.9.12`) |
| [`IntelBluetoothFirmware-r128/`](IntelBluetoothFirmware-r128/README.md) | Patch | `lshbluesky/IntelBluetoothFirmware` @ `8190bcc` | GPL-3.0 | Intel AX210 Bluetooth S4 hibernation stack-UAF fix + 2026-09-23 AX210 firmware note |
| [`SimpleHDA-guide/`](SimpleHDA-guide/README.md) | Guide | `laobamac/SimpleHDA` + your Apple KDK | — | How to build `SimpleHDA.kext` yourself |

Build commands are summarised in [docs/BUILD.md](../docs/BUILD.md#2-custom-kexts).
