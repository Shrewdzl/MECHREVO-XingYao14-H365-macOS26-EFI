# Generic Strix Point OpenCore Template

English | [简体中文](README_CN.md)

A board-independent starting point for AMD Ryzen AI 300 series (Strix Point) laptops and Mini PCs on macOS 26. Board-specific ACPI patches, PCI paths and audio settings have been removed.

## Contents

| Path | Purpose |
|---|---|
| `EFI/OC/config.plist` | Template configuration with placeholder SMBIOS; kext entries labelled upstream / build / self-build |
| `EFI/OC/ACPI/` | `SSDT-EC-USBX-LAPTOP` and `SSDT-S3-FAKE` (with `.dsl` sources in `dsl/`) |
| `scripts/set-cpu-cores.py` | Sets the AMD Vanilla core-count patch to 8, 10, 12 or 16 cores |
| `scripts/fetch-thirdparty-kexts.sh` | Lists or downloads the standard upstream kexts |

## Steps

```bash
python3 scripts/set-cpu-cores.py 10 --dry-run
python3 scripts/set-cpu-cores.py 10
bash scripts/fetch-thirdparty-kexts.sh --list
```

Then generate your own `SSDT-PLUG-ALT.aml` and SMBIOS, add your PCI paths, and install the GPU driver. The complete walkthrough is in [docs/PORTING.md](../../docs/PORTING.md).
