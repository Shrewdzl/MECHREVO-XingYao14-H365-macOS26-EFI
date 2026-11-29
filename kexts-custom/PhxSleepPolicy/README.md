# PhxSleepPolicy

English | [简体中文](README_CN.md)

Installs an `IOPMrootDomain` sleep policy handler before `X86PlatformPlugin` so Modern Standby-only AMD Phoenix / Strix Point laptops (whose firmware lacks working S3) always enter **S4 hibernation** (`pmset hibernatemode 25`) rather than unrecoverable S3 deep idle.

## Prerequisites

1. Pair with `SSDT-S3-FAKE.aml` in `EFI/OC/ACPI/`.
2. Configure macOS power management:
   ```bash
   sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
   ```
3. Clone [acidanthera/MacKernelSDK](https://github.com/acidanthera/MacKernelSDK).

## Build

```bash
git clone https://github.com/acidanthera/MacKernelSDK.git
MACKERNELSDK="$PWD/MacKernelSDK" ./build.sh
```

The compiled bundle is written to `build/PhxSleepPolicy.kext`. Copy it into `EFI/OC/Kexts/` and load it right after `Lilu.kext`.
