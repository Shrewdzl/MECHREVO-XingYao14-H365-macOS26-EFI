# ForbiddenItlwm + BTLEAdvFixup Patch (`r149`, macOS 26 AirDrop)

English | [简体中文](README_CN.md)

- **Upstream Repository**: [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm)
- **Upstream Tag / Exact Commit**: `v0.6.0-beta.4` (`938a8d9` / `938a8d9cdf5e74b70c2a4194d3b3f8d37b82454d`)
- **License**: GPL-2.0 (see `LICENSE`)
- **Patch File**: `patch_r149.diff`

No prebuilt binaries or Intel firmware blobs are included in this directory.

## What This Patch Changes

- `BTLEAdvFixup/*`: Hardens macOS 26 (Tahoe) `bluetoothd` + Intel HCI/LE advertisement patching and updates `tools/build_btleadv.py` deployment target to macOS `10.15` so zero unresolved `IOService` symbols occur against Tahoe `BootKernelExtensions.kc`.
- `ForbiddenItlwm/*` & `itlwm/hal_iwx/ItlIwx.cpp`: Native Tahoe Skywalk/WCL Wi-Fi + AWDL/AirDrop coexistence and TX/RX queue improvements for Intel AX210 (`8086:2725`).
- `tests/*` & `tools/*`: Matching unit tests and build helper updates.

## Build Instructions

Prerequisites:
- macOS Command Line Tools (`clang` / `clang++`) and `python3`
- [acidanthera/MacKernelSDK](https://github.com/acidanthera/MacKernelSDK)
- `Lilu.kext` SDK headers (`Lilu.kext/Contents/Resources/Headers` and `Library/plugin_start.cpp`)

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 938a8d9
git apply /path/to/patch_r149.diff

# Build ForbiddenItlwm.kext for macOS 26 (Tahoe) native Wi-Fi + AWDL
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK

# Build BTLEAdvFixup.kext (Lilu plugin for Tahoe bluetoothd + Intel LE Adv)
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

> **Important**: Ensure OpenCore Legacy Patcher (OCLP) Wi-Fi root patches are **not** installed. Pair `ForbiddenItlwm.kext` and `BTLEAdvFixup.kext` with `BlueToolFixup.kext`, `IntelBluetoothFirmware.kext`, `built-in = <01>` on the Wi-Fi PCI path, and the `-btlfxallowanyaddr -btleadv -itlawdl*` boot arguments documented in `../../efi/generic-strix-point/README.md`.
