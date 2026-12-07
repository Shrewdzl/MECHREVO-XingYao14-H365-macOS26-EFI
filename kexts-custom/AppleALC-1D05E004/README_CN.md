# Realtek ALC256（`1D05:E004`，Layout 21）AppleALC 补丁

[English](README.md) | 简体中文

| | |
|---|---|
| 上游 | [acidanthera/AppleALC](https://github.com/acidanthera/AppleALC) @ `c44a22f` |
| 许可 | BSD-3-Clause（见 `LICENSE`） |
| 补丁 | `applealc_1d05e004_r152.patch` |

此补丁**仅**适用于 AMD FCH 音频控制器（`1022:15e3`）上子系统 ID 为 `1D05:E004` 的 Realtek ALC256。其他机器请使用原版 AppleALC。

## 修改内容

- `Resources/ALC256/layout21.xml`、`Resources/ALC256/Platforms21.xml`：扬声器、耳机与内置数字麦克风的路由。
- `Resources/PinConfigs.kext/Contents/Info.plist`：layout 21 的引脚配置。

## 构建

```bash
git clone https://github.com/acidanthera/AppleALC.git
cd AppleALC
git checkout c44a22f
git apply /path/to/applealc_1d05e004_r152.patch
git clone https://github.com/acidanthera/MacKernelSDK.git
# 将 Lilu.kext（含 Contents/Resources/Headers）放到 ./Lilu.kext
xcodebuild -configuration Release
```

将 `build/Release/AppleALC.kext` 复制到 `EFI/OC/Kexts/`，并设置 `alcid=21`（或 `layout-id = <15000000>`）。macOS 26 还需要 `SimpleHDA.kext`，见 [SimpleHDA 自编译指南](../SimpleHDA-guide/README_CN.md)。
