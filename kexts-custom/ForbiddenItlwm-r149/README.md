# ForbiddenItlwm and BTLEAdvFixup Patch (macOS 26 Wi-Fi and AirDrop)

English | [简体中文](README_CN.md)

| | |
|---|---|
| Upstream | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) `v0.7.0-beta.3` (`5271d05e224987004f71fce303347aa3597f203f`) |
| License | GPL-2.0 (see `LICENSE`) |
| Patch | `patch_v0.7.0-beta.3.diff` |

No prebuilt binaries or Intel firmware are included.

## Changes

- `ForbiddenItlwm/*`, `itlwm/hal_iwx/ItlIwx.cpp`: S4 hibernation sleep/resume guard covering all AWDL / MCC / RFKILL timers, `systq` tasks, `itlAwStartTimer`, and multi-peer parked queue cleanup (`ItlAWDLInterface::quiesceForSleep()`).
- `BTLEAdvFixup/*` (`0.9.12`): removes the false-matching `extendedConnectionFind2672` pattern for macOS 26.7.2 (`25G332`), preserving clean 2673 pattern matching, fast BLE discovery, and wireless Instant Hotspot (`-btleadvlocalkeys -btleadvirklist`); deployment target set to macOS 10.15 for macOS 26 kernel collection linking.
- `tools/*`: macOS 10.15 link flags and MacKernelSDK universal library path support.

## Build

Requires the Command Line Tools, Python 3, [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) and the Lilu SDK headers.

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 5271d05
git apply /path/to/patch_v0.7.0-beta.3.diff
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

## Usage

- Use together with `BlueToolFixup.kext` (`2.7.3+` with `-btlfxa2dpcheck`) and `IntelBluetoothFirmware.kext`, and set `built-in = <01>` on the Wi-Fi PCI path.
- Load order in `Kernel → Add`: `Lilu` → `BlueToolFixup` → `IntelBluetoothFirmware` → `BTLEAdvFixup` → `ForbiddenItlwm`.
- Add the streamlined boot-args listed in [docs/PORTING.md](../../docs/PORTING.md#6-boot-args) (`keepsyms=1 -btlfxallowanyaddr -btlfxa2dpcheck -btleadv itlwm_lqmint=15 -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist -itlwmwpa3`).
- Do not install OpenCore Legacy Patcher Wi-Fi root patches at the same time.
