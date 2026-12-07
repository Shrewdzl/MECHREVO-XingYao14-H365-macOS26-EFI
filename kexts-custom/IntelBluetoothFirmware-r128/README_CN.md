# IntelBluetoothFirmware 补丁（休眠唤醒后的蓝牙）

[English](README.md) | 简体中文

| | |
|---|---|
| 上游 | [lshbluesky/IntelBluetoothFirmware](https://github.com/lshbluesky/IntelBluetoothFirmware) @ `8190bcc` |
| 许可 | GPL-3.0（见 `LICENSE`） |
| 补丁 | `intelbt_s4_fix_r128.patch` |

修复 AMD Strix Point 上 S4 休眠唤醒后 Intel AX210 蓝牙控制器（`8087:0032`）的重新初始化与 USB 管道恢复。修改文件：`IntelBluetoothOpsGen3.cpp`、`USBDeviceController.cpp`、`USBDeviceController.hpp`。

不包含 Intel 蓝牙固件，固件随上游仓库一起获取。

## 构建

```bash
git clone https://github.com/lshbluesky/IntelBluetoothFirmware.git
cd IntelBluetoothFirmware
git checkout 8190bcc
git apply /path/to/intelbt_s4_fix_r128.patch
xcodebuild -scheme IntelBluetoothFirmware -configuration Release
```

将 `IntelBluetoothFirmware.kext` 复制到 `EFI/OC/Kexts/`，与 `BlueToolFixup.kext`（使用隔空投送时还有 `BTLEAdvFixup.kext`）放在一起。不要同时启用 `IntelBTPatcher.kext` 与 `BTLEAdvFixup.kext`。
