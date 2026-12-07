# Porting to Other Strix Point Machines

English | [简体中文](PORTING_CN.md)

For AMD Ryzen AI 300 series (Strix Point, Radeon 880M / 890M) laptops and Mini PCs other than the MECHREVO XingYao 14.

> [!CAUTION]
> Do not copy the ACPI patches or PCI paths from `efi/board-mechrevo-xingyao-h365/`. They match that board's firmware only. Start from [`efi/generic-strix-point/EFI/OC/config.plist`](../efi/generic-strix-point/EFI/OC/config.plist).

## 1. BIOS

- Secure Boot: Disabled. Fast Boot: Disabled.
- Above 4G Decoding / Re-Size BAR: leave enabled if available.
- UMA Frame Buffer Size: Auto or 4 GB recommended. Smaller sizes are handled by the GPU driver but are less tested.

## 2. CPU Core Count

The AMD Vanilla patches (`Kernel → Patch`, entries 0–3) must match your CPU's **physical** core count, otherwise macOS hangs or panics at boot.

| CPU | Physical cores | Command |
|---|---:|---|
| 8-core Ryzen AI 7 models | 8 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 8` |
| Ryzen AI 9 365 / H 365 | 10 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 10` |
| Ryzen AI 9 HX 370 / HX 375 | 12 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12` |
| 16-core Zen 5 models | 16 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 16` |

Use `--dry-run` to preview, or `--config path/to/config.plist` to edit another file.

## 3. ACPI

The template ships two SSDTs that are generic for Strix Point laptops (compiled `.aml` plus readable `.dsl` in `ACPI/dsl/`):

- `SSDT-EC-USBX-LAPTOP` — fake embedded controller device and USB power properties.
- `SSDT-S3-FAKE` — exposes an `_S3` sleep state to macOS so that sleep can be redirected to hibernation (pair with `PhxSleepPolicy.kext`).

Generate `SSDT-PLUG-ALT.aml` for your own firmware with [SSDTTime](https://github.com/corpnewt/SSDTTime) (processor namespaces differ between boards), copy it to `EFI/OC/ACPI/` and enable it under `ACPI → Add`.

## 4. SMBIOS and Device Properties

- Generate `MacBookPro16,1` serials with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and replace the placeholders under `PlatformInfo → Generic`.
- Under `DeviceProperties → Add`, using your own PCI paths:
  - Wi-Fi card: `built-in = <01>` (needed for Continuity and AirDrop).
  - Audio controller (`HDEF`): `layout-id` as 4-byte little-endian data, e.g. layout 21 = `<15000000>`; or use `alcid=XX` in `boot-args`.

## 5. Kexts

Entries in the template's `Kernel → Add` are labelled by origin:

- **upstream** — standard kexts; list or download them with `bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list` (or `--fetch <dir>`).
- **build** — built from this repository: `PhxBringup.kext` (GPU driver) and the kexts in [`kexts-custom/`](../kexts-custom/README.md).
- **self-build** — `SimpleHDA.kext`, see [SimpleHDA-guide](../kexts-custom/SimpleHDA-guide/README.md).

## 6. Boot-args

Template baseline:

```text
acpi=0x01040000 -amfipassbeta ipc_control_port_options=0 phxdebug=1
```

`phxdebug=1` is required by the GPU driver; never remove it. Optional additions:

| Purpose | Boot-args |
|---|---|
| Verbose boot and panic symbols | `-v keepsyms=1` |
| Audio layout (AppleALC) | `alcid=XX` |
| Intel Wi-Fi with two-way AirDrop (`ForbiddenItlwm` + `BTLEAdvFixup`) | `-btlfxallowanyaddr -btleadv -itlawdlcoexprobe -itlawdliface -itlawdlnativeup -itlawdlcoexrx -itlawdlcoextx -itlawdlcoexmulti -itlawdlcoexdata -itlawdlmitx -itlawdlelicit -itlawdlcaps -itlawdlsvcmerge -itlawdlawsync itlawdlintcoal=4 -itlawdlcoexbatx -itlawdlcoexpeerpause -itlawdlcoexbatrace itlawdltxqueue=4096 itlwm_lqmint=15` |
| Relaxed AMFI for unsigned local tools | `amfi=0x80 amfi_get_out_of_my_way=0x1` (only if needed; `AMFIPass` is preferred) |

Relaxing AMFI lowers system security. It is needed to load the GPU userspace components, which are not signed by Apple.

Display-related boot-args for the GPU driver are listed in [TROUBLESHOOTING.md](TROUBLESHOOTING.md#gpu-and-display-boot-args).

## 7. OpenCore Quirks

- `Booter → Quirks`: `DevirtualiseMmio`, `RebuildAppleMemoryMap`, `SyncRuntimePermissions`, `DiscardHibernateMap`, `FixupAppleEfiImages` = `true`; `SetupVirtualMap` = `false`.
- `Kernel → Quirks`: `ProvideCurrentCpuInfo`, `DisableLinkeditJettison` (needed by `SimpleHDA`), `PanicNoKextDump` = `true`.
- If boot hangs at `ExitBootServices` on Insyde or Lenovo firmware with very large MMIO regions, use the OpenCore build with the `lenovo-mmio-split` patch, see [BUILD.md](BUILD.md#4-opencore-with-lenovo-mmio-split).

## 8. GPU Driver

Install the GPU driver as described in the [driver repository](https://github.com/Shrewdzl/strix-point-radeon-macos). Its [porting guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/PORTING.md) covers what differs between machines: UMA size, panel and backlight detection, Mini PCs without a panel, HDMI port mapping, and the embedded controller. In short:

- HDMI is off by default; probe your port before enabling it.
- Do **not** add `-phxtongfangec` unless your machine uses the same TongFang EC as the reference laptop.

## 9. Audio

- Identify your codec (for example ALC256, ALC257, ALC295, ALC287) and subsystem ID under Windows or Linux, then set `alcid=XX` or `layout-id`.
- Use the patched AppleALC in [`kexts-custom/AppleALC-1D05E004`](../kexts-custom/AppleALC-1D05E004/README.md) **only** for ALC256 with subsystem `1D05:E004`; everyone else should use stock AppleALC.
- On macOS 26 you also need `SimpleHDA.kext`, see [SimpleHDA-guide](../kexts-custom/SimpleHDA-guide/README.md).

## 10. Wi-Fi and Bluetooth

- **Intel AX210 / AX200:** supported. Build the patched kexts from [`kexts-custom/`](../kexts-custom/README.md) and set `built-in = <01>` on the Wi-Fi PCI path. AirDrop works best on 5 GHz (channel 149 / 80 MHz) and with Universal Control on nearby Macs turned off.
- **MediaTek MT7922 / MT7925, Qualcomm:** no usable macOS 26 driver. Replace an M.2 2230 card with an Intel AX210 if possible, otherwise use a USB adapter and disable the Intel kexts.

## 11. Sleep

Strix Point laptops usually support Modern Standby (S0ix) only. Use `SSDT-S3-FAKE.aml` + [`PhxSleepPolicy.kext`](../kexts-custom/PhxSleepPolicy/README.md) to turn sleep into hibernation, and set:

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```
