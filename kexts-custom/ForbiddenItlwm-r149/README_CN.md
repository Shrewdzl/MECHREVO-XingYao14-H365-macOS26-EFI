# ForbiddenItlwm + BTLEAdvFixup 补丁（`r149`，macOS 26 AirDrop）

[English](README.md) | 简体中文

- **上游仓库**：[retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm)
- **上游标签 / 精确 Commit**：`v0.6.0-beta.4`（`938a8d9` / `938a8d9cdf5e74b70c2a4194d3b3f8d37b82454d`）
- **许可证**：GPL-2.0（见 `LICENSE`）
- **补丁文件**：`patch_r149.diff`

本目录不包含任何预编译二进制或 Intel 闭源固件文件。

## 补丁变更内容

- `BTLEAdvFixup/*`：加固 macOS 26 (Tahoe) 下 `bluetoothd` 与 Intel HCI/LE 广播补丁，并将 `tools/build_btleadv.py` 的部署目标调整为 macOS `10.15`，确保针对 Tahoe `BootKernelExtensions.kc` 零未解析 `IOService` 符号错误。
- `ForbiddenItlwm/*` 与 `itlwm/hal_iwx/ItlIwx.cpp`：面向 Intel AX210（`8086:2725`）优化 Tahoe 原生 Skywalk/WCL Wi-Fi 与 AWDL/AirDrop 共存及收发队列处理。
- `tests/*` 与 `tools/*`：同步更新配套单元测试与构建辅助脚本。

## 构建步骤

前置依赖：
- macOS Command Line Tools（`clang` / `clang++`）与 `python3`
- [acidanthera/MacKernelSDK](https://github.com/acidanthera/MacKernelSDK)
- `Lilu.kext` SDK 头文件（`Lilu.kext/Contents/Resources/Headers` 与 `Library/plugin_start.cpp`）

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 938a8d9
git apply /path/to/patch_r149.diff

# 编译适用于 macOS 26 (Tahoe) 原生 Wi-Fi + AWDL 的 ForbiddenItlwm.kext
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK

# 编译 BTLEAdvFixup.kext（面向 Tahoe bluetoothd + Intel LE Adv 的 Lilu 插件）
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

> **重要提示**：请确认**未安装** OpenCore Legacy Patcher (OCLP) 的 Wi-Fi Root Patch。将 `ForbiddenItlwm.kext` 与 `BTLEAdvFixup.kext` 搭配 `BlueToolFixup.kext`、`IntelBluetoothFirmware.kext`、Wi-Fi PCI 路径的 `built-in = <01>` 以及 [../../efi/generic-strix-point/README_CN.md](../../efi/generic-strix-point/README_CN.md) 中记录的 `-btlfxallowanyaddr -btleadv -itlawdl*` 启动参数一起使用。
