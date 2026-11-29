# ItlXhciKick

English | [简体中文](README_CN.md)

Lightweight IOKit kernel extension that periodically drains AMD Strix Point xHCI transfer event rings (1 ms cadence) to prevent ~2-second USB mouse/keyboard input stalls on macOS 26.

## Build

Prerequisites: macOS Command Line Tools (or Xcode) providing `clang++` and `Kernel.framework` headers.

```bash
./build.sh
```

To point at a specific macOS SDK explicitly:

```bash
SDK_PATH=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk ./build.sh
```

The compiled bundle is written to `build/ItlXhciKick.kext`. Copy it into `EFI/OC/Kexts/` and ensure its entry is enabled in `EFI/OC/config.plist`.
