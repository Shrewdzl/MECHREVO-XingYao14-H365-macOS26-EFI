# Board Reference: MECHREVO Xingyao (Ryzen AI 9 H 365 / Strix Point)

English | [简体中文](README_CN.md)

Complete, privacy-sanitized OpenCore reference configuration and ACPI tables for MECHREVO Xingyao / WUJIE15XA-class laptops running macOS 26 (Tahoe).

> **Zero-Compile Prebuilt EFI (GitHub Releases `v1.0-preview`)**:
> For the exact same model (**MECHREVO XingYao 14 / Ryzen AI 9 H 365**), you do **not** need to compile OpenCore or kexts manually—download `EFI-mechrevo-xingyao14-h365-v1.0-preview.zip` directly from [GitHub Releases (`v1.0-preview`)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases/tag/v1.0-preview):
> 1. Extract and copy `EFI/` to your ESP, then generate unique SMBIOS identifiers (`MacBookPro16,1`) with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) in `EFI/OC/config.plist` (`SimpleHDA.kext` is excluded due to Apple copyright and disabled by default so you can boot immediately).
> 2. After booting macOS 26 (portable `PhxBringup.kext 1.0.83` is already included), install the Radeon 880M Metal 4 + VCN 4.0.5 iGPU stack in one command via [Shrewdzl/strix-point-radeon-macos Releases (`v1.0-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) (`sudo ./install.sh`), and configure S4 hibernation (`pmset`).
> *(This git repository stays pure source/config without binaries; use the release archive above for ready-to-boot binaries.)*

## Verified Hardware Baseline

| Subsystem | Hardware / Identifier | Driver / Configuration |
|---|---|---|
| CPU | AMD Ryzen AI 9 H 365 (10C/20T, Strix Point, Zen 5) | AMD Vanilla `Kernel -> Patch [00..03]` set to `0x0A` (10 physical cores), `RestrictEvents` `revcpuname` |
| iGPU | AMD Radeon 880M (RDNA 3.5 / Strix Point) | `PhxBringup.kext` (built from `../../gpu-driver/`) |
| Firmware | InsydeH2O UEFI (Modern Standby / S0ix only) | Custom OpenCore with `lenovo-mmio-split`, 4 Insyde ACPI patches + 5 SSDTs |
| Audio | AMD FCH Azalia `1022:15e3` + Realtek ALC256 (`1D05:E004`) | `AppleALC.kext` (`kexts-custom/AppleALC-1D05E004`, `alcid=21`, `layout-id=<15000000>`) + self-built `SimpleHDA.kext` |
| Wi-Fi | Intel AX210 (`8086:2725`) at `PciRoot(0x0)/Pci(0x2,0x3)/Pci(0x0,0x0)` | `ForbiddenItlwm.kext` (`kexts-custom/ForbiddenItlwm-r149`), `built-in=<01>` |
| Bluetooth | Intel AX210 BT (`8087:0032`) | `BlueToolFixup.kext` + `IntelBluetoothFirmware.kext` (`kexts-custom/IntelBluetoothFirmware-r128`) + `BTLEAdvFixup.kext` |
| Touchpad | Goodix GXTP5100 (`\_SB.I2CA.TPDG`) on `AMDI0030` GPIO pin 8 | `VoodooI2C.kext` + `VoodooGPIO.kext` + `VoodooI2CHID.kext` + `VoodooInput.kext` |
| USB / Input | AMD Strix Point xHCI + built-in UVC camera (`XHC0.RHUB.PRT3`) | `ItlXhciKick.kext` (`kexts-custom/ItlXhciKick`) + `_UPC` ACPI patch |
| Sleep / Hibernation | No firmware S3 (`_S3` hidden) | `SSDT-S3-FAKE.aml` + `PhxSleepPolicy.kext` (`kexts-custom/PhxSleepPolicy`) + `pmset -a hibernatemode 25` |

## Included Files

- `config.plist`: Sanitized full reference configuration (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`, and `DefaultVolume` replaced with placeholders; verbose boot args `-v` and `keepsyms=1` and disabled legacy kext entries removed). **`phxdebug=1` is intentionally retained and must NOT be removed**: it is not an ordinary log switch, but a required gate enabling userspace GPU firmware/bring-up loaders (`phxwake_fast`, `bringup5.sh`, `mesboot`, `phxhdmi`, `phxgcg`) to call privileged `PhxBringup` interfaces (selectors 100–116).
- `ACPI/*.aml` & `ACPI/dsl/*.dsl`:
  1. `SSDT-EC-USBX-LAPTOP`: Fake embedded controller + USBX power properties.
  2. `SSDT-PLUG-ALT`: Processor object declarations (`CPUR` / `PLUG-ALT`) for macOS power management.
  3. `SSDT-ALIB`: Wrapper paired with the `ALIB -> XLIB` rename to fix `AE_AML_NO_RETURN_VALUE` on `ALIB(1, 0x0C)`.
  4. `SSDT-FnKeys`: Maps EC `_Q0A`/`_Q0B` (renamed to `XQ0A`/`XQ0B`) to `KBC0` for Fn+F1/F2 brightness keys and F10 Insert `RMCF` handling.
  5. `SSDT-S3-FAKE`: Exposes `_S3` under Darwin so macOS triggers `PhxSleepPolicy` S4 hibernation cleanly.

## Insyde BIOS `ACPI -> Patch` Summary

1. `ALIB -> XLIB` (scoped to AMD ALIB SSDT, paired with `SSDT-ALIB.aml`).
2. Enable `XHC0.RHUB.PRT3._UPC` (`Zero -> One`) so the built-in UVC camera stays visible on macOS.
3. `EC0._Q0A -> XQ0A` (Fn+F1 brightness down, paired with `SSDT-FnKeys.aml`).
4. `EC0._Q0B -> XQ0B` (Fn+F2 brightness up, paired with `SSDT-FnKeys.aml`).

> **Warning**: These 4 binary ACPI patches are strictly tied to this board's Insyde DSDT/SSDT layout. Do **not** blindly copy them to another motherboard; start from `../generic-strix-point/` instead.

## Custom OpenCore `lenovo-mmio-split` Patch

Stock OpenCore `DevirtualiseMmio` can fail or hang during `ExitBootServices` on Strix Point / Insyde laptops whose UEFI memory map exposes a large contiguous runtime MMIO range covering critical registers alongside devirtualizable MMIO.

- Build OpenCorePkg with the `lenovo-mmio-split` patch applied to `OpenRuntime` / `OcAppleBootPolicy` MMIO devirtualisation logic so oversized MMIO descriptors are split cleanly instead of partially unmapped or skipped.
- Keep `Booter -> Quirks -> DevirtualiseMmio = true`, `RebuildAppleMemoryMap = true`, `SyncRuntimePermissions = true`, `SetupVirtualMap = false`, and `DiscardHibernateMap = true` as configured in `config.plist`.

## Recommended BIOS Settings

- **Secure Boot**: Disabled
- **Fast Boot**: Disabled
- **UMA Frame Buffer Size**: Auto / 4 GB (or higher if available for iGPU stability)
- **SVM / Virtualization**: Enabled (optional; does not conflict with `EnableVmx = false` in OpenCore)
- **Wake on USB / Modern Standby**: Keep default; configure macOS hibernation via:
  ```bash
  sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
  ```

## Before First Boot

1. Generate unique `PlatformInfo -> Generic` identifiers (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`) with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS).
2. Populate `EFI/OC/Kexts/` using `../generic-strix-point/scripts/fetch-thirdparty-kexts.sh` plus your local builds from `../../gpu-driver/` and `../../kexts-custom/`.
3. Build `SimpleHDA.kext` and install `AppleHDAHALPlugIn.bundle` legally from Apple KDK by following `../../kexts-custom/SimpleHDA-guide/README.md` (no Apple proprietary binaries are shipped in this repository).
