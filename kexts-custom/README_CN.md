# 自定义与修改版 kext

[English](README.md) | 简体中文

本 EFI 在标准上游 kext 之外所需 kext 的源码与补丁。此处不存放预编译 kext、Apple 二进制或固件；编译好的 kext 在 Release EFI 中提供。

| 目录 | 类型 | 上游基础 | 许可 | 用途 |
|---|---|---|---|---|
| [`ItlXhciKick/`](ItlXhciKick/README_CN.md) | 原创 | — | 项目默认 | 每 1 ms 处理 AMD xHCI 事件环，修复 USB 鼠标/键盘约 2 秒的卡顿 |
| [`PhxSleepPolicy/`](PhxSleepPolicy/README_CN.md) | 原创 | — | 项目默认 | 在仅支持现代待机的笔记本上强制使用 S4 休眠 |
| [`AppleALC-1D05E004/`](AppleALC-1D05E004/README_CN.md) | 补丁 | `acidanthera/AppleALC` @ `c44a22f` | BSD-3-Clause | ALC256（`1D05:E004`）layout 21：扬声器与内置麦克风 |
| [`ForbiddenItlwm-r149/`](ForbiddenItlwm-r149/README_CN.md) | 补丁 | `retropineaple/ForbiddenItlwm` `v0.7.0-beta.3` @ `5271d05` | GPL-2.0 | macOS 26 Intel Wi-Fi（WPA3）、双向隔空投送、纯无线 Instant Hotspot 与 S4 休眠护栏（`ForbiddenItlwm` + `BTLEAdvFixup 0.9.12`） |
| [`IntelBluetoothFirmware-r128/`](IntelBluetoothFirmware-r128/README_CN.md) | 补丁 | `lshbluesky/IntelBluetoothFirmware` @ `8190bcc` | GPL-3.0 | Intel AX210 蓝牙 S4 休眠栈 UAF 修复与 2026-09-23 固件说明 |
| [`SimpleHDA-guide/`](SimpleHDA-guide/README_CN.md) | 指南 | `laobamac/SimpleHDA` + 你自己的 Apple KDK | — | 自行编译 `SimpleHDA.kext` 的方法 |

构建命令汇总见 [docs/BUILD_CN.md](../docs/BUILD_CN.md#2-自定义-kext)。
