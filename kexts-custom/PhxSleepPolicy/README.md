# PhxSleepPolicy

English | [简体中文](README_CN.md)

Installs a sleep policy handler in `IOPMrootDomain` (before `X86PlatformPlugin`) so that AMD Phoenix / Strix Point laptops without working S3 always go into **S4 hibernation** instead of a sleep state they cannot wake from.

## Requirements

1. `SSDT-S3-FAKE.aml` in `EFI/OC/ACPI/`.
2. macOS power settings:

   ```bash
   sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
   ```

## Build

```bash
git clone https://github.com/acidanthera/MacKernelSDK.git
MACKERNELSDK="$PWD/MacKernelSDK" ./build.sh
```

The kext is written to `build/PhxSleepPolicy.kext`. Copy it to `EFI/OC/Kexts/` and load it right after `Lilu.kext`.
