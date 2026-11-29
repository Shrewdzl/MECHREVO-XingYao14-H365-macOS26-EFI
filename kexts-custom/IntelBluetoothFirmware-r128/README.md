# IntelBluetoothFirmware S4 Hibernation Resume Patch (`r128`)

English | [简体中文](README_CN.md)

- **Upstream Repository**: [lshbluesky/IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware)
- **Exact Base Commit**: `8190bcc`
- **License**: GPL-3.0 (see `LICENSE`)
- **Patch File**: `intelbt_s4_fix_r128.patch`

No Intel closed-source Bluetooth firmware blobs (`.sfi` / `.ddc` / `.bseq` / `.bin`) are included in this directory; firmware files are fetched only when you clone upstream locally.

## What This Patch Changes

- `IntelBluetoothFirmware/IntelBluetoothOpsGen3.cpp`
- `IntelBluetoothFirmware/USBDeviceController.cpp`
- `IntelBluetoothFirmware/USBDeviceController.hpp`

Fixes Intel Gen3 (AX210 `8087:0032`) Bluetooth controller re-initialization and USB pipe recovery after S4 hibernation resume on AMD Strix Point systems.

## Build Instructions

```bash
git clone https://github.com/lshbluesky/IntelBluetoothFirmware.git
cd IntelBluetoothFirmware
git checkout 8190bcc
git apply /path/to/intelbt_s4_fix_r128.patch

# Follow upstream Xcode build instructions to produce IntelBluetoothFirmware.kext
xcodebuild -scheme IntelBluetoothFirmware -configuration Release
```

Copy the resulting `IntelBluetoothFirmware.kext` into `EFI/OC/Kexts/` alongside `BlueToolFixup.kext` (and `BTLEAdvFixup.kext` if using AirDrop). Do **not** enable legacy `IntelBTPatcher.kext` when using `BTLEAdvFixup.kext` on macOS 26.
