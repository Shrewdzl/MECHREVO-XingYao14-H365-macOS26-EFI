# ForbiddenItlwm and BTLEAdvFixup Patch (macOS 26 Wi-Fi and AirDrop)

English | [简体中文](README_CN.md)

| | |
|---|---|
| Upstream | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) `v0.6.0-beta.4` (`938a8d9cdf5e74b70c2a4194d3b3f8d37b82454d`) |
| License | GPL-2.0 (see `LICENSE`) |
| Patch | `patch_r149.diff` |

No prebuilt binaries or Intel firmware are included.

## Changes

- `ForbiddenItlwm/*`, `itlwm/hal_iwx/ItlIwx.cpp`: native macOS 26 Wi-Fi together with AWDL (AirDrop), plus TX/RX queue improvements for Intel AX210 (`8086:2725`).
- `BTLEAdvFixup/*`: Bluetooth LE advertising fixes for macOS 26 `bluetoothd` with Intel controllers; deployment target set to macOS 10.15 so the kext links cleanly against the macOS 26 kernel collection.
- `tests/*`, `tools/*`: matching tests and build helper updates.

## Build

Requires the Command Line Tools, Python 3, [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) and the Lilu SDK headers.

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 938a8d9
git apply /path/to/patch_r149.diff
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

## Usage

- Use together with `BlueToolFixup.kext` and `IntelBluetoothFirmware.kext`, and set `built-in = <01>` on the Wi-Fi PCI path.
- Add the `-btlfxallowanyaddr -btleadv -itlawdl…` boot-args listed in [docs/PORTING.md](../../docs/PORTING.md#6-boot-args).
- Do not install OpenCore Legacy Patcher Wi-Fi root patches at the same time.
