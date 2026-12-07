# IntelBluetoothFirmware Patch (Bluetooth After Hibernation)

English | [简体中文](README_CN.md)

| | |
|---|---|
| Upstream | [lshbluesky/IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware) @ `8190bcc` |
| License | GPL-3.0 (see `LICENSE`) |
| Patch | `intelbt_s4_fix_r128.patch` |

Fixes re-initialisation of the Intel AX210 Bluetooth controller (`8087:0032`) and USB pipe recovery after S4 hibernation on AMD Strix Point. Changed files: `IntelBluetoothOpsGen3.cpp`, `USBDeviceController.cpp`, `USBDeviceController.hpp`.

No Intel Bluetooth firmware is included; it comes with the upstream clone.

## Build

```bash
git clone https://github.com/lshbluesky/IntelBluetoothFirmware.git
cd IntelBluetoothFirmware
git checkout 8190bcc
git apply /path/to/intelbt_s4_fix_r128.patch
xcodebuild -scheme IntelBluetoothFirmware -configuration Release
```

Copy `IntelBluetoothFirmware.kext` to `EFI/OC/Kexts/` next to `BlueToolFixup.kext` (and `BTLEAdvFixup.kext` for AirDrop). Do not enable `IntelBTPatcher.kext` together with `BTLEAdvFixup.kext`.
