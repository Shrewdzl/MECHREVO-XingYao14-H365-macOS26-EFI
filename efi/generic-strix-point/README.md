# Generic AMD Strix Point OpenCore Template (macOS 26)

English | [简体中文](README_CN.md)

This template is a board-agnostic starting point for AMD Ryzen AI 300 series (**Strix Point**) laptops running macOS 26 (Tahoe). Board-specific Insyde ACPI patches, PCI device paths, and audio layout overrides have been removed.

## Quick Start

1. **Patch Physical Core Count** (`Kernel -> Patch [00..03]`):
   ```bash
   python3 scripts/set-cpu-cores.py 10   # Choose 8, 10, 12, or 16 physical cores
   ```
   Use `--dry-run` first to preview the updated `Replace` bytes (`08` / `0A` / `0C` / `10`).

2. **Generate Unique SMBIOS Identifiers**:
   Replace the placeholders in `EFI/OC/config.plist` under `PlatformInfo -> Generic` using [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) (target model: `MacBookPro16,1`):
   - `SystemSerialNumber` (`C02XXXXXXXXX`)
   - `MLB` (`C0200000000000000`)
   - `SystemUUID` (`00000000-0000-0000-0000-000000000000`)
   - `ROM` (`<112233445566>`, replace with your NIC MAC address or a random 6-byte value)

3. **Obtain Upstream Kexts & OpenCore Binaries**:
   ```bash
   bash scripts/fetch-thirdparty-kexts.sh --list
   ```
   Optionally pass `--fetch <output_dir>` to download the latest upstream GitHub Release archives, and build the project-specific kexts from `../../gpu-driver/` and `../../kexts-custom/`.

4. **Add Board-Specific ACPI & DeviceProperties**:
   - Keep `SSDT-EC-USBX-LAPTOP.aml` and `SSDT-S3-FAKE.aml` (included in `EFI/OC/ACPI/`, readable sources in `EFI/OC/ACPI/dsl/`).
   - Generate `SSDT-PLUG-ALT.aml` matching your own DSDT processor namespace using [SSDTTime](https://github.com/corpnewt/SSDTTime) and add it to `ACPI -> Add`.
   - Fill `DeviceProperties -> Add` with your own PCI paths:
     - Built-in Wi-Fi slot: `built-in = <01>` (required for native Wi-Fi / Continuity / AirDrop).
     - HDA Audio controller (`HDEF`): `layout-id` as 4-byte little-endian data (for example, layout `21` = `<15000000>`), or pass `alcid=XX` in `boot-args`.

## `boot-args` Reference

The generic template ships with a minimal clean baseline under `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args`:

```text
acpi=0x01040000 -amfipassbeta ipc_control_port_options=0 phxdebug=1
```

> **Important (`phxdebug=1` is mandatory — do NOT remove)**: `phxdebug=1` is **not** an ordinary verbose log switch. It is required by userspace GPU firmware and bring-up tools (`phxwake_fast`, `bringup5.sh`, `mesboot`, `phxhdmi`, `phxgcg`) to invoke privileged `PhxBringup` user-client interfaces (selectors 100–116). Removing `phxdebug=1` will block GPU firmware initialization and hardware acceleration.

Append optional flags according to your hardware and debugging needs:

| Scenario | Flags to Append | Notes |
|---|---|---|
| Legacy `PhxBringup` b78 compatibility | `-phxexperimental` | Needed only if running older `PhxBringup` builds that gate experimental Strix Point paths behind this flag |
| Verbose boot & kernel symbolication | `-v` (optional: `keepsyms=1`) | Enables verbose boot log and panic symbolication (`phxdebug=1` is already required in the baseline above) |
| Audio Codec selection (`AppleALC`) | `alcid=XX` | Replace `XX` with your codec's supported layout ID (e.g., `alcid=21` for ALC256 `1D05:E004`) |
| Intel Wi-Fi + Bidirectional AirDrop (`ForbiddenItlwm` + `BTLEAdvFixup`) | `-btlfxallowanyaddr -btleadv -itlawdlcoexprobe -itlawdliface -itlawdlnativeup -itlawdlcoexrx -itlawdlcoextx -itlawdlcoexmulti -itlawdlcoexdata -itlawdlmitx -itlawdlelicit -itlawdlcaps -itlawdlsvcmerge -itlawdlawsync itlawdlintcoal=4 -itlawdlcoexbatx -itlawdlcoexpeerpause -itlawdlcoexbatrace itlawdltxqueue=4096 itlwm_lqmint=15` | Requires `ForbiddenItlwm.kext`, `BTLEAdvFixup.kext`, `BlueToolFixup.kext`, and `IntelBluetoothFirmware.kext` (see `../../kexts-custom/ForbiddenItlwm-r149/`) |
| Relaxed AMFI for unsigned test binaries | `amfi=0x80 amfi_get_out_of_my_way=0x1` | Only if required by your local unsigned tooling; `AMFIPass.kext` with `-amfipassbeta` is preferred |

## Kext Inventory (`Kernel -> Add`)

All disabled/obsolete entries (`IntelBTPatcher.kext`, `AirportItlwm-Tahoe.kext`, `itlwm.kext`) have been removed. Every remaining entry in `config.plist` is annotated with its source:

- **`[upstream]`**: Standard open-source kexts listed in `scripts/fetch-thirdparty-kexts.sh`.
- **`[build]`**: Built from source or upstream + patch inside `../../gpu-driver/` (`PhxBringup.kext`) and `../../kexts-custom/` (`PhxSleepPolicy.kext`, `ItlXhciKick.kext`, `ForbiddenItlwm.kext`, `BTLEAdvFixup.kext`, `IntelBluetoothFirmware.kext`, optional `AppleALC-1D05E004`).
- **`[self-build]`**: `SimpleHDA.kext` must be built locally by the user following `../../kexts-custom/SimpleHDA-guide/README.md`.

## OpenCore Boot Requirements on Strix Point

- `Booter -> Quirks`: `DevirtualiseMmio = true`, `RebuildAppleMemoryMap = true`, `SyncRuntimePermissions = true`, `SetupVirtualMap = false`, `DiscardHibernateMap = true`, `FixupAppleEfiImages = true`.
- `Kernel -> Quirks`: `ProvideCurrentCpuInfo = true`, `DisableLinkeditJettison = true` (required by `SimpleHDA`), `PanicNoKextDump = true`.
- If your Insyde/Lenovo/OEM UEFI firmware exposes oversized contiguous MMIO regions that cause `EXIT_BS` hangs under `DevirtualiseMmio`, build OpenCore with the `lenovo-mmio-split` patch (see `../board-mechrevo-xingyao-h365/README.md`).
