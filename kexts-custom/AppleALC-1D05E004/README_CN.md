# Realtek ALC256（`1D05:E004`，Layout 21）AppleALC 补丁

[English](README.md) | 简体中文

- **上游仓库**：[acidanthera/AppleALC](https://github.com/acidanthera/AppleALC)
- **精确基线 Commit**：`c44a22f`
- **许可证**：BSD-3-Clause（见 `LICENSE`）
- **补丁文件**：`applealc_1d05e004_r152.patch`

## 补丁变更内容

- `Resources/ALC256/layout21.xml` 与 `Resources/ALC256/Platforms21.xml`：为 AMD FCH Azalia（`1022:15e3`）上子系统 ID 为 `1D05:E004` 的 Realtek ALC256 配置扬声器、耳机与内置数字麦克风（DMIC）路由。
- `Resources/PinConfigs.kext/Contents/Info.plist`：更新 layout 21 对应的 PinConfig 动词配置。

## 构建步骤

```bash
git clone https://github.com/acidanthera/AppleALC.git
cd AppleALC
git checkout c44a22f
git apply /path/to/applealc_1d05e004_r152.patch

git clone https://github.com/acidanthera/MacKernelSDK.git
# 将含 Contents/Resources/Headers 的 debug/release 版 Lilu.kext 放入 ./Lilu.kext
xcodebuild -configuration Release
```

编译完成后，将 `build/Release/AppleALC.kext` 复制到 `EFI/OC/Kexts/`，并在 `boot-args` 中设置 `alcid=21`（或在 `DeviceProperties` 中写入 `layout-id = <15000000>`）。在 macOS 26 (Tahoe) 上需搭配本地自建的 `SimpleHDA.kext` 使用（详见 [../SimpleHDA-guide/README_CN.md](../SimpleHDA-guide/README_CN.md)）。
