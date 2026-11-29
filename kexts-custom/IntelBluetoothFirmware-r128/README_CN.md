# IntelBluetoothFirmware S4 休眠唤醒修复补丁（`r128`）

[English](README.md) | 简体中文

- **上游仓库**：[lshbluesky/IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware)
- **精确基线 Commit**：`8190bcc`
- **许可证**：GPL-3.0（见 `LICENSE`）
- **补丁文件**：`intelbt_s4_fix_r128.patch`

本目录不包含任何 Intel 闭源蓝牙固件文件（`.sfi` / `.ddc` / `.bseq` / `.bin`）；相关固件仅在用户本地克隆上游仓库时获取。

## 补丁变更内容

- `IntelBluetoothFirmware/IntelBluetoothOpsGen3.cpp`
- `IntelBluetoothFirmware/USBDeviceController.cpp`
- `IntelBluetoothFirmware/USBDeviceController.hpp`

修复 AMD Strix Point 平台在 S4 休眠唤醒后 Intel Gen3（AX210 `8087:0032`）蓝牙控制器的重新初始化与 USB 管道恢复问题。

## 构建步骤

```bash
git clone https://github.com/lshbluesky/IntelBluetoothFirmware.git
cd IntelBluetoothFirmware
git checkout 8190bcc
git apply /path/to/intelbt_s4_fix_r128.patch

# 按上游 Xcode 构建说明编译 IntelBluetoothFirmware.kext
xcodebuild -scheme IntelBluetoothFirmware -configuration Release
```

将生成的 `IntelBluetoothFirmware.kext` 与 `BlueToolFixup.kext`（如需 AirDrop 还需搭配 `BTLEAdvFixup.kext`）一并放入 `EFI/OC/Kexts/`。在 macOS 26 上使用 `BTLEAdvFixup.kext` 时请**不要**同时启用旧版 `IntelBTPatcher.kext`。
