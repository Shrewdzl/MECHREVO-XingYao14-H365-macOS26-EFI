# AppleALC Patch for Realtek ALC256 (`1D05:E004`, Layout 21)

English | [简体中文](README_CN.md)

| | |
|---|---|
| Upstream | [acidanthera/AppleALC](https://github.com/acidanthera/AppleALC) @ `c44a22f` |
| License | BSD-3-Clause (see `LICENSE`) |
| Patch | `applealc_1d05e004_r152.patch` |

Use this patch **only** for Realtek ALC256 with subsystem ID `1D05:E004` on the AMD FCH audio controller (`1022:15e3`). Other machines should use stock AppleALC.

## Changes

- `Resources/ALC256/layout21.xml`, `Resources/ALC256/Platforms21.xml`: speaker, headphone and internal digital microphone routing.
- `Resources/PinConfigs.kext/Contents/Info.plist`: pin configuration for layout 21.

## Build

```bash
git clone https://github.com/acidanthera/AppleALC.git
cd AppleALC
git checkout c44a22f
git apply /path/to/applealc_1d05e004_r152.patch
git clone https://github.com/acidanthera/MacKernelSDK.git
# place a Lilu.kext (with Contents/Resources/Headers) at ./Lilu.kext
xcodebuild -configuration Release
```

Copy `build/Release/AppleALC.kext` to `EFI/OC/Kexts/` and set `alcid=21` (or `layout-id = <15000000>`). On macOS 26 you also need `SimpleHDA.kext`, see [SimpleHDA-guide](../SimpleHDA-guide/README.md).
