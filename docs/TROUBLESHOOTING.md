# Troubleshooting

English | [简体中文](TROUBLESHOOTING_CN.md)

Test every `config.plist` change or new kext from a USB drive first, and keep a known-good EFI there.

## Boot Problems

| Symptom | What to try |
|---|---|
| Hang or panic early in boot on a non-reference machine | Check the CPU core count patch ([PORTING.md](PORTING.md#2-cpu-core-count)) and your `SSDT-PLUG-ALT` |
| Hang at `ExitBootServices` | Use the OpenCore build from the release EFI and keep `DevirtualiseMmio = true`, `SetupVirtualMap = false` |
| Panic while the GPU driver loads | Boot once with `-v keepsyms=1 -phxbringupoff -phxfboff`; if you reach a software-rendered desktop, the base EFI is fine |
| Black or corrupted internal screen | Add `-strixfboff`; if the picture returns, try `-strixsdr`, `-strix8bit`, `-strix60` one at a time without it |
| Stutter or no signal after plugging in HDMI | Add `-strixnoext`, then probe the HDMI port (see the driver's [porting guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/PORTING.md)) |
| No sound | `SimpleHDA.kext` must be built, added and enabled; check `alcid` |

## GPU and Display Boot-args

| Boot-arg | Effect |
|---|---|
| `phxdebug=1` | Required by the GPU driver; never remove |
| `-phxbringupoff` | Disable GPU initialisation (software-rendered desktop) |
| `-phxfboff` | Disable all driver framebuffers |
| `-strixfboff` | Do not load `StrixAMDFB`; fall back to the firmware framebuffer |
| `-strixsdr` / `strixhdr=4` | Disable HDR / force the HDR10 pipeline |
| `-strix8bit` / `-strix10bit` | Force 8-bit / 10-bit colour |
| `-strix60` | Lock the internal panel to 60 Hz |
| `-strixbuiltin` / `-strixextonly` | Treat the main display as built-in / use external displays only |
| `-strixnoext` | Disable external HDMI |
| `-shdaoff` | Disable `SimpleHDA` without editing `config.plist` |

The full list and the recovery switch files are in the driver's [troubleshooting guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/TROUBLESHOOTING.md).

## Wi-Fi, Bluetooth and AirDrop

- Do not install OpenCore Legacy Patcher Wi-Fi root patches together with `ForbiddenItlwm`.
- Do not enable `IntelBTPatcher.kext` together with `BTLEAdvFixup.kext`.
- For AirDrop, prefer a 5 GHz network (channel 149 / 80 MHz) and turn off Universal Control on nearby Macs if transfers stall.
- **Cold boot after updating Intel Bluetooth firmware**: Intel AX210 Bluetooth firmware resides in on-chip RAM; a warm reboot keeps the old firmware loaded. Power off completely once and power back on after updating `IntelBluetoothFirmware.kext`.
- **Apple Watch `sudo` (`pam_watchid`)**: If Apple Watch approval for `sudo` stops working, remove `-btleadvlocalkeys` and `-btleadvirklist` from `boot-args` (disables wireless Instant Hotspot only).
- **Before macOS OTA updates**: Temporarily remove `-btleadv` and `-btleadv*` from `boot-args` before running a macOS software update so memory-patched `bluetoothd` does not interfere with update verification. After the update, `phxboot.sh` automatically restores `PhxGPU` from its local backup if macOS cleared it.
- **Quick self-check**: Run `./PostInstall/check_system.sh` from the release archive to print a sanitized status report for GPU, Metal, VCN, Wi-Fi/AWDL, Bluetooth, and hibernation.

## Sleep

- Run `pmset -g` and check that `hibernatemode` is `25`.
- `SSDT-S3-FAKE.aml` and `PhxSleepPolicy.kext` must both be enabled; `PhxSleepPolicy.kext` should load right after `Lilu.kext`.
