# Strix Point macOS 26 OpenCore EFI Configurations

English | [简体中文](README_CN.md)

This directory provides a two-layer, privacy-sanitized OpenCore configuration layout for AMD Ryzen AI 300 series (**Strix Point**, Zen 5 / RDNA 3.5) laptops running macOS 26 (Tahoe):

| Layer | Directory | Purpose |
|---|---|---|
| Layer 1 (Generic) | `generic-strix-point/` | Clean, board-agnostic Strix Point OpenCore template (`config.plist`, universal SSDTs, CPU core-count script, upstream kext catalog) |
| Layer 3 (Board Reference) | `board-mechrevo-xingyao-h365/` | Complete sanitized reference configuration for MECHREVO Xingyao / WUJIE15XA-class (Ryzen AI 9 H 365, 10C/20T, Radeon 880M, Insyde BIOS, ALC256 `1D05:E004`, Intel AX210) |

## Compliance & Privacy Guarantees

- All SMBIOS identifiers (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`) and `Misc -> Boot -> DefaultVolume` are replaced with placeholders (`C02XXXXXXXXX`, `C0200000000000000`, `00000000-0000-0000-0000-000000000000`, `112233445566`, `LastBootedVolume`). Generate unique values with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) before signing into Apple services.
- No proprietary Apple binaries (`SimpleHDA.kext` binary, `AppleHDAHALPlugIn.bundle`) or closed-source Intel/AMD firmware blobs are bundled.
- Every `.aml` table is paired with its disassembled `.dsl` source under `ACPI/dsl/`.
