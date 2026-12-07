# ForbiddenItlwm 与 BTLEAdvFixup 补丁（macOS 26 Wi-Fi 与隔空投送）

[English](README.md) | 简体中文

| | |
|---|---|
| 上游 | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) `v0.6.0-beta.4`（`938a8d9cdf5e74b70c2a4194d3b3f8d37b82454d`） |
| 许可 | GPL-2.0（见 `LICENSE`） |
| 补丁 | `patch_r149.diff` |

不包含任何预编译二进制或 Intel 固件。

## 修改内容

- `ForbiddenItlwm/*`、`itlwm/hal_iwx/ItlIwx.cpp`：macOS 26 原生 Wi-Fi 与 AWDL（隔空投送）共存，并改进 Intel AX210（`8086:2725`）的收发队列。
- `BTLEAdvFixup/*`：修复 macOS 26 `bluetoothd` 搭配 Intel 控制器时的蓝牙 LE 广播；部署目标设为 macOS 10.15，使 kext 能正常链接 macOS 26 内核集合。
- `tests/*`、`tools/*`：对应的测试与构建辅助更新。

## 构建

需要 Command Line Tools、Python 3、[MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) 与 Lilu SDK 头文件。

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 938a8d9
git apply /path/to/patch_r149.diff
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

## 使用

- 与 `BlueToolFixup.kext`、`IntelBluetoothFirmware.kext` 配合使用，并在无线网卡 PCI 路径上设置 `built-in = <01>`。
- 添加 [docs/PORTING_CN.md](../../docs/PORTING_CN.md#6-boot-args) 中列出的 `-btlfxallowanyaddr -btleadv -itlawdl…` 启动参数。
- 不要同时安装 OpenCore Legacy Patcher 的 Wi-Fi root 补丁。
