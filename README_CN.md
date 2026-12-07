# 机械革命 星耀 14（Ryzen AI 9 H 365）macOS 26 EFI

[English](README.md) | 简体中文

[![Release](https://img.shields.io/github/v/release/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI?include_prereleases&label=release)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases)
![macOS](https://img.shields.io/badge/macOS-26%20Tahoe-blue)
![OpenCore](https://img.shields.io/badge/bootloader-OpenCore-lightgrey)
[![License](https://img.shields.io/badge/license-multi--license-lightgrey)](LICENSE)

> **AI 生成声明**：代码由 Gemini4neon 与 Claude Opus 5.5 生成，GitHub 说明文档由 Gemini4neon 生成。

用于在 **机械革命 星耀 14（AMD Ryzen AI 9 H 365 / Radeon 880M）** 上运行 macOS 26 (Tahoe) 的 OpenCore EFI，并通过开源驱动 [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos) 实现核显加速。仓库同时提供面向其他 Strix Point 笔记本与 Mini PC 的通用模板和移植指南。

> [!WARNING]
> 当前为预览版。板级 EFI 仅适用于本机型。请在 U 盘上保留一份可正常引导的备用 EFI。

## 硬件配置

| 部件 | 型号 | macOS 驱动 |
|---|---|---|
| CPU | AMD Ryzen AI 9 H 365（10 核 20 线程，Zen 5） | AMD Vanilla 补丁（10 核）、`RestrictEvents` |
| 核显 | AMD Radeon 880M（RDNA 3.5） | [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)（EFI 内含 `PhxBringup.kext` 1.0.83） |
| 屏幕 | 2880×1800 120 Hz OLED | `StrixAMDFB`（GPU 驱动的一部分） |
| 固件 | InsydeH2O UEFI，仅支持现代待机（S0ix），同方模具 | 打了 `lenovo-mmio-split` 补丁的定制 OpenCore |
| 声卡 | Realtek ALC256（子系统 `1D05:E004`） | 修改版 `AppleALC`（layout 21）+ 自行编译的 `SimpleHDA` |
| Wi-Fi / 蓝牙 | Intel AX210 | 修改版 `ForbiddenItlwm`、`IntelBluetoothFirmware`、`BlueToolFixup`、`BTLEAdvFixup` |
| 触控板 | Goodix GXTP5100（I2C HID） | `VoodooI2C`、`VoodooI2CHID` |
| 键盘 | PS/2 | `VoodooPS2Controller` |
| USB | AMD xHCI | `ItlXhciKick`（修复输入延迟） |
| SMBIOS | `MacBookPro16,1` | — |

## 工作状态

| 功能 | 状态 | 说明 |
|---|---|---|
| 核显加速（Metal）、120 Hz 桌面 | ✅ | 首次开机后需安装 GPU 驱动 |
| 硬件视频解码与编码 | ✅ | H.264、HEVC、VP9（仅解码）、AV1；8/10-bit、HDR10 |
| 内屏亮度滑块 | ✅ | |
| 外接 HDMI（最高 4K60 / 1440p120） | ✅ | 默认关闭；用驱动安装器的 `--with-hdmi` 启用 |
| 休眠（S4）与唤醒 | ✅ | 本机固件无 S3，睡眠强制走 S4；唤醒后约 1 秒重建 GPU |
| CPU 电源管理 | ✅ | 含开机或唤醒后 CPU 停留在 2.0 GHz 的修复 |
| Wi-Fi 6E | ✅ | |
| 蓝牙（含唤醒后） | ✅ | |
| 隔空投送（双向） | ✅ | 已通过普通 5 GHz 路由器测试；建议使用 149 信道 / 80 MHz |
| 内置扬声器与麦克风 | ✅ | 需自行编译 `SimpleHDA.kext`（因版权原因未附带） |
| 触控板、USB 输入 | ✅ | |
| 键盘 | ✅ | |
| 电池状态、摄像头 | ⚠️ | 驱动已配置，尚未逐项记录测试结果 |
| Fn+F1 / Fn+F2 亮度键 | ⚠️ | 通过 `SSDT-FnKeys` 映射，状态待确认 |
| 3.5 mm 耳机孔 / 耳麦 | ⚠️ | 音频布局中已配置，未测试 |
| HDMI 音频、HDMI 2.1 FRL、USB-C 视频输出 | ❌ | GPU 驱动未实现 |
| 指纹识别 | ❌ | 无 macOS 驱动 |
| 无线随航热点（不接线的 Instant Hotspot） | ❌ | 非 Apple 无线网卡无法实现 |
| 杜比视界 | ❌ | 仅支持 SDR 与 HDR10 |

## 快速开始

1. 从 [Releases](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases) 下载 `EFI-mechrevo-xingyao14-h365-<版本>.zip` 并校验。
2. 设置 BIOS，填入你自己的 SMBIOS 序列号。
3. 进入 macOS 26 后，从 [strix-point-radeon-macos Releases](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 安装 GPU 驱动。
4. 开启休眠。

详细步骤见 **[docs/INSTALL_CN.md](docs/INSTALL_CN.md)**。

**其他 Strix Point 笔记本或 Mini PC？** 请不要使用板级 EFI，从通用模板开始并阅读 [docs/PORTING_CN.md](docs/PORTING_CN.md)。如果只需要 GPU 驱动，请直接前往 [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)。

## 文档

| 文档 | 内容 |
|---|---|
| [安装指南](docs/INSTALL_CN.md) | BIOS 设置、Release EFI、SMBIOS、GPU 驱动、休眠、声卡 |
| [移植指南](docs/PORTING_CN.md) | 通用模板、CPU 核心数、ACPI、boot-args、其他机型的声卡与 Wi-Fi |
| [从源码构建](docs/BUILD_CN.md) | GPU 驱动、修改版 kext、上游 kext、OpenCore |
| [故障排查](docs/TROUBLESHOOTING_CN.md) | 引导问题、显示、HDMI、应急恢复 |
| [板级参考](efi/board-mechrevo-xingyao-h365/README_CN.md) | 本机型的 ACPI 表、ACPI 补丁与 Quirks |
| [自定义 kext](kexts-custom/README_CN.md) | 本 EFI 使用的原创 kext 与上游 kext 补丁 |

## 仓库结构

```text
efi/
  board-mechrevo-xingyao-h365/   本机型的 config.plist 与 ACPI（仅源码）
  generic-strix-point/           面向其他 Strix Point 机型的通用模板
kexts-custom/                    原创 kext 与上游 kext 补丁
gpu-driver/                      GPU 驱动源码快照（见 strix-point-radeon-macos）
docs/                            各类指南
tools/                           发布审计脚本
```

仓库只包含源码与配置，可直接引导的二进制以 Release 压缩包形式发布。

## 已知问题

- `SimpleHDA.kext` 不能再分发，自行编译前声卡不可用。
- `config.plist` 中的序列号为占位值，替换前切勿登录 Apple 服务。
- GPU 驱动栈仍是预览版，且只在本机型上测试过。

## 许可

各模块保留各自的许可，详见 [LICENSE](LICENSE) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。`gpu-driver/kernel/PhxAccel/` 与 `gpu-driver/userspace/NVMTLDriver/` 采用 **PolyForm Noncommercial License 1.0.0（仅限非商业用途）**。修改版 kext 遵循其上游许可（GPL-2.0、GPL-3.0、BSD-3-Clause）。仓库不含 Apple 二进制或闭源固件。

## 致谢

NullMoth Systems、StrixArc、nullarc、Cobalt64 与 Mesa、Acidanthera、retropineaple（ForbiddenItlwm）、lshbluesky（IntelBluetoothFirmware）、laobamac（SimpleHDA）、VoodooI2C、corpnewt 以及 AMD-OSX 社区。完整列表见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
