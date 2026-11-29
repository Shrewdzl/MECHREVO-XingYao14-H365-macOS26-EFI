# 定制与补丁 Kext 集合（仅含源码与补丁 Diff）

[English](README.md) | 简体中文

本目录包含面向 Strix Point macOS 26 (Tahoe) 内核扩展的**纯源码、干净的上游 Diff 补丁、构建脚本与合规自建指南**。

本目录**零闭源二进制或固件分发**：不含任何预编译 `.kext` 二进制、不含任何 Apple `SimpleHDA` / `AppleHDAHALPlugIn.bundle` 二进制，亦不含任何 Intel/AMD 闭源固件文件。

| 目录 | 类型 | 上游基线 / Commit | 许可证 | 用途 |
|---|---|---|---|---|
| [`ItlXhciKick/`](ItlXhciKick/README_CN.md) | 原创源码 | 自研 | 项目默认（MIT） | AMD xHCI 1 ms 传输事件轮询（消除约 2 s 的 USB HID 卡顿） |
| [`PhxSleepPolicy/`](PhxSleepPolicy/README_CN.md) | 原创源码 | 自研 | 项目默认（MIT） | 在仅支持 Modern Standby 的 Phoenix/Strix Point 笔记本上强制进入 S4 休眠 |
| [`AppleALC-1D05E004/`](AppleALC-1D05E004/README_CN.md) | Unified Diff 补丁 | `acidanthera/AppleALC` @ `c44a22f` | BSD-3-Clause | Realtek ALC256（`1D05:E004`）layout 21 四扬声器与内置麦克风支持 |
| [`ForbiddenItlwm-r149/`](ForbiddenItlwm-r149/README_CN.md) | Unified Diff 补丁 | `retropineaple/ForbiddenItlwm` `v0.6.0-beta.4` @ `938a8d9` | GPL-2.0 | macOS 26 原生 Intel Wi-Fi + 双向 AWDL AirDrop（`ForbiddenItlwm` + `BTLEAdvFixup`） |
| [`IntelBluetoothFirmware-r128/`](IntelBluetoothFirmware-r128/README_CN.md) | Unified Diff 补丁 | `lshbluesky/IntelBluetoothFirmware` @ `8190bcc` | GPL-3.0 | Intel AX210 蓝牙 S4 休眠唤醒稳定性修复 |
| [`SimpleHDA-guide/`](SimpleHDA-guide/README_CN.md) | 仅构建指南 | `laobamac/SimpleHDA` + 用户合法 Apple KDK | 仅指南 | `SimpleHDA.kext` 与 `AppleHDAHALPlugIn.bundle` 合规本地自建说明 |
