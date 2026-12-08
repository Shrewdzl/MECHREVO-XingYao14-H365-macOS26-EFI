# IntelBluetoothFirmware Patch (Bluetooth After Hibernation)

English | [简体中文](README_CN.md)

| | |
|---|---|
| Upstream | [lshbluesky/IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware) @ `8190bcc` |
| License | GPL-3.0 (see `LICENSE`) |
| Patch | `intelbt_s4_fix_r128.patch` |

Fixes Intel AX210 Bluetooth (`8087:0032`) stack UAF, re-initialisation, and USB pipe recovery after S4 hibernation wake on AMD Strix Point (`IntelBluetoothOpsGen3.cpp`, `USBDeviceController.cpp`, `USBDeviceController.hpp`).

No Intel Bluetooth firmware is included in this source repository; it comes with the upstream clone (the `v1.1-preview` prebuilt Release EFI bundles the 2026-09-23 AX210 `ibt-0041-0041.sfi` firmware `23.50.26393.82251`). After updating Intel Bluetooth firmware, perform one full power-off and cold boot so on-chip RAM reloads the new firmware.

## Build

```bash
git clone https://github.com/lshbluesky/IntelBluetoothFirmware.git
cd IntelBluetoothFirmware
git checkout 8190bcc
git apply /path/to/intelbt_s4_fix_r128.patch
xcodebuild -scheme IntelBluetoothFirmware -configuration Release
```

Copy `IntelBluetoothFirmware.kext` to `EFI/OC/Kexts/` next to `BlueToolFixup.kext` (and `BTLEAdvFixup.kext` for AirDrop). Do not enable `IntelBTPatcher.kext` together with `BTLEAdvFixup.kext`.
