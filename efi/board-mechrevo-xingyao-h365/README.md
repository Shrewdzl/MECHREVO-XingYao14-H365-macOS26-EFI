# Board Reference: MECHREVO XingYao 14 (Ryzen AI 9 H 365)

English | [简体中文](README_CN.md)

OpenCore configuration and ACPI tables for this model, in source form. For a ready-to-boot EFI, use the [release archive](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases) and follow [docs/INSTALL.md](../../docs/INSTALL.md).

## Files

| File | Purpose |
|---|---|
| `config.plist` | Full configuration. Serial numbers, `ROM` and `DefaultVolume` are placeholders |
| `ACPI/SSDT-EC-USBX-LAPTOP.aml` | Fake embedded controller and USB power properties |
| `ACPI/SSDT-PLUG-ALT.aml` | Processor objects for macOS power management |
| `ACPI/SSDT-ALIB.aml` | Wrapper for the AMD `ALIB` method (paired with the `ALIB → XLIB` rename) to avoid an ACPI error on `ALIB(1, 0x0C)` |
| `ACPI/SSDT-FnKeys.aml` | Routes EC queries `_Q0A` / `_Q0B` (Fn+F1 / Fn+F2) to brightness keys |
| `ACPI/SSDT-S3-FAKE.aml` | Exposes `_S3` to macOS so sleep can be turned into hibernation by `PhxSleepPolicy.kext` |
| `ACPI/dsl/*.dsl` | Readable source of each table |

## ACPI Patches (`ACPI → Patch`)

1. `ALIB → XLIB` in the AMD ALIB table (paired with `SSDT-ALIB`).
2. `XHC0.RHUB.PRT3._UPC`: `Zero → One`, so the built-in camera port stays visible to macOS.
3. `EC0._Q0A → XQ0A` (Fn+F1, paired with `SSDT-FnKeys`).
4. `EC0._Q0B → XQ0B` (Fn+F2, paired with `SSDT-FnKeys`).

> [!WARNING]
> These patches match this board's Insyde firmware byte for byte. Do not use them on other machines; start from [`../generic-strix-point/`](../generic-strix-point/README.md).

## Device Notes

| Device | Configuration |
|---|---|
| CPU | AMD Vanilla `Kernel → Patch` entries 0–3 set to 10 cores (`0x0A`); `RestrictEvents` for the CPU name |
| Audio | `layout-id = <15000000>` (layout 21) / `alcid=21`, patched `AppleALC`. `SimpleHDA.kext` is **disabled** by default in both this `config.plist` and the release EFI so it boots out of the box; set `Enabled = true` after adding your self-built `SimpleHDA.kext` |
| Wi-Fi | Intel AX210 at `PciRoot(0x0)/Pci(0x2,0x3)/Pci(0x0,0x0)` with `built-in = <01>` |
| Touchpad | Goodix GXTP5100 (`\_SB.I2CA.TPDG`) on `AMDI0030` GPIO pin 8 |
| Sleep | No firmware S3; `SSDT-S3-FAKE` + `PhxSleepPolicy.kext` + `hibernatemode 25` |

## Booter Quirks

This firmware needs the OpenCore build with the `lenovo-mmio-split` patch (see [docs/BUILD.md](../../docs/BUILD.md#4-opencore-with-lenovo-mmio-split)) together with `DevirtualiseMmio = true`, `RebuildAppleMemoryMap = true`, `SyncRuntimePermissions = true`, `SetupVirtualMap = false` and `DiscardHibernateMap = true`.
