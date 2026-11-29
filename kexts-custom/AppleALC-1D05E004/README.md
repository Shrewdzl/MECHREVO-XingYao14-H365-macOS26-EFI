# AppleALC Patch for Realtek ALC256 (`1D05:E004`, Layout 21)

English | [简体中文](README_CN.md)

- **Upstream Repository**: [acidanthera/AppleALC](https://github.com/acidanthera/AppleALC)
- **Exact Base Commit**: `c44a22f`
- **License**: BSD-3-Clause (see `LICENSE`)
- **Patch File**: `applealc_1d05e004_r152.patch`

## What This Patch Changes

- `Resources/ALC256/layout21.xml` & `Resources/ALC256/Platforms21.xml`: Configures speaker, headphone, and internal digital microphone routing for Realtek ALC256 on AMD FCH Azalia (`1022:15e3`) with subsystem ID `1D05:E004`.
- `Resources/PinConfigs.kext/Contents/Info.plist`: Updates pin configuration verbs for layout 21.

## Build Instructions

```bash
git clone https://github.com/acidanthera/AppleALC.git
cd AppleALC
git checkout c44a22f
git apply /path/to/applealc_1d05e004_r152.patch

git clone https://github.com/acidanthera/MacKernelSDK.git
# Place debug/release Lilu.kext (with Contents/Resources/Headers) into ./Lilu.kext
xcodebuild -configuration Release
```

After building, copy `build/Release/AppleALC.kext` to `EFI/OC/Kexts/` and set `alcid=21` in `boot-args` (or `layout-id = <15000000>` in `DeviceProperties`). On macOS 26 (Tahoe), pair with self-built `SimpleHDA.kext` (see `../SimpleHDA-guide/README.md`).
