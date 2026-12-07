# ItlXhciKick

English | [简体中文](README_CN.md)

A small IOKit kext that drains the AMD Strix Point xHCI transfer event rings every 1 ms. It prevents the roughly 2-second USB mouse and keyboard stalls seen on macOS 26.

## Build

Requires Xcode or the Command Line Tools (`clang++` and the `Kernel.framework` headers).

```bash
./build.sh
# or with an explicit SDK:
SDK_PATH=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk ./build.sh
```

The kext is written to `build/ItlXhciKick.kext`. Copy it to `EFI/OC/Kexts/` and make sure its `Kernel → Add` entry is enabled.
