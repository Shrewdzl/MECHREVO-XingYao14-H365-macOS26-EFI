# 机械革命 星耀 14（Ryzen AI 9 H 365）macOS 26 EFI

[English](README.md) | 简体中文

[![Release](https://img.shields.io/github/v/release/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI?include_prereleases&label=release)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases)
![macOS](https://img.shields.io/badge/macOS-26%20Tahoe-blue)
![OpenCore](https://img.shields.io/badge/bootloader-OpenCore-lightgrey)
[![License](https://img.shields.io/badge/license-multi--license-lightgrey)](LICENSE)

> **AI 生成声明**：代码由 Gemini4neon 与 Claude Opus 5.5 生成，GitHub 说明文档由 Gemini4neon 生成。

用于在 **机械革命 星耀 14（AMD Ryzen AI 9 H 365 / Radeon 880M）** 上运行 macOS 26 (Tahoe) 的 OpenCore EFI，并通过开源驱动 [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos) 实现核显加速。仓库同时提供面向其他 Strix Point 笔记本与 Mini PC 的通用模板和移植指南。

> [!WARNING]
> 当前为预览版（`v1.2-preview`）。预编译板级 EFI 仅适用于本机型。请始终在 U 盘上保留一份可正常引导的备用 EFI。

## 3 步开箱即用（免编译）

如果你是同机型 **机械革命 星耀 14（Ryzen AI 9 H 365）**，无需编译任何代码：

1. **复制 `EFI/`**：从 [Releases](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases) 下载 `EFI-mechrevo-xingyao14-h365-v1.2-preview.zip`，解压后直接将 `EFI/` 文件夹复制到 macOS 26 安装 U 盘或本机 EFI 分区。
2. **改 4 项 BIOS**：关闭 `Secure Boot` 与 `Fast Boot`，将 `UMA Frame Buffer Size` 设为 `Auto` 或 `4 GB`（见下表），直接引导进入 macOS 26。
3. **进系统一条命令完成收尾**：在解压目录打开终端执行：
   ```bash
   ./PostInstall/install_gpu.sh
   ```
   脚本会自动下载（或识别本地已下载的）`strix-point-radeon-macos-v1.2-preview.tar.gz`，强制校验 SHA-256 后安装 Radeon 880M 核显驱动并配置 S4 休眠。登录 Apple 服务前，再用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 替换占位三码即可。

完整图文步骤见 **[docs/INSTALL_CN.md](docs/INSTALL_CN.md)**。

**其他 Strix Point 笔记本或 Mini PC？** 请不要使用板级 EFI，从通用模板开始并阅读 [docs/PORTING_CN.md](docs/PORTING_CN.md)。如果只需要核显驱动，请直接前往 [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)。

## BIOS 必改表

| 选项 | 推荐值 | 说明 |
|---|---|---|
| Secure Boot | `Disabled` | OpenCore 引导必需 |
| Fast Boot | `Disabled` | 确保硬件与 USB 完整初始化 |
| UMA Frame Buffer Size | `Auto` 或 `4 GB` | 供 Radeon 880M 核显使用 |
| SVM / 虚拟化 | `可选` | 与本 EFI 不冲突 |

## 硬件配置

| 部件 | 型号 | macOS 驱动 |
|---|---|---|
| CPU | AMD Ryzen AI 9 H 365（10 核 20 线程，Zen 5） | AMD Vanilla 补丁（10 核）、`RestrictEvents` |
| 核显 | AMD Radeon 880M（RDNA 3.5） | [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)（EFI 内含 `PhxBringup.kext` 1.0.90） |
| 屏幕 | 2880×1800 120 Hz OLED | `StrixAMDFB`（GPU 驱动的一部分） |
| 固件 | InsydeH2O UEFI，仅支持现代待机（S0ix），同方模具 | 打了 `lenovo-mmio-split` 补丁的定制 OpenCore |
| 声卡 | Realtek ALC256（子系统 `1D05:E004`） | 修改版 `AppleALC`（layout 21）+ 自行编译的 `SimpleHDA` |
| Wi-Fi / 蓝牙 | Intel AX210 | `ForbiddenItlwm` `0.7.0-beta.3`、`BTLEAdvFixup` `0.9.12`、`BlueToolFixup` `2.7.3`、`IntelBluetoothFirmware` `2.5.3`（2026-09-23 固件） |
| 触控板 | Goodix GXTP5100（I2C HID） | `VoodooI2C`、`VoodooI2CHID` |
| 键盘 | PS/2 | `VoodooPS2Controller` |
| USB | AMD xHCI | `ItlXhciKick`（修复输入延迟） |
| SMBIOS | `MacBookPro16,1` | 已内置脱敏占位值，可先开机，登录 Apple ID 前替换 |

## `v1.2-preview` 更新亮点

本次更新将 `PhxBringup.kext` 升级至 `1.0.90` 并同步 `v1.2-preview` 核显驱动全栈，优化了显存直写翻页、桌面合成、RADV 命令流与后台调度，提高了插电和电池模式下 120 Hz 系统动画与窗口拖动的流畅度，并降低了核显功耗与发热。

- **升级 `PhxBringup.kext`（`1.0.90`）并同步 `strix-point-radeon-macos v1.2-preview` 全栈**：开箱 EFI 配套 `v1.2-preview` 核显驱动发布包（`./PostInstall/install_gpu.sh` 自动获取 `strix-point-radeon-macos-v1.2-preview.tar.gz`）。
- **零 SDMA 三槽直写翻页与原生 Submit 搭车**：桌面合成帧经单次融合 GPU diff/detile 直接写入 3 槽直扫区（`0` 次 SDMA 回退），并通过 RADV 原生 Submit 搭车附带翻页提交，省去每帧冗余 MMIO 轮询。
- **硬件 LUT 与夜览（Night Shift）管线色彩同步**：启用 CoreDisplay 硬件 LUT 模式（`PhxAccel` → `StrixAMDFB` DCN 3.5 `CM_GAMUT_REMAP` / `CM_GAMCOR`），原生支持夜览色温平滑切换。
- **VBL 协同后台限流（`bg_pace_v2`）与 Zen 5 P-core 亲和**：多窗口负载下优先保障 WindowServer 帧预算并将合成线程绑定至 Zen 5 P-core，降低了电池模式下的队列等待。
- **Mesa / RADV PM4 命令流瘦身（`-35%` 至 `-52%`）**：对着色器预取、未变动态渲染状态及小表面 DCC clear 去重，同时保持 VCN 4.0.5 全部硬件编解码零回归。
- **插电 / 电池双场景 118–119 fps 流畅与低功耗**：2880×1800 120 Hz OLED 面板上 Dock / Finder 交互实测达 `118–119 fps`（`99.2%–99.8%` 1-VBL 命中），电池态芯片功耗约 `11.9–13.1 W`，温度约 `52–55 °C`。

## 工作状态

| 功能 | 状态 | 说明 |
|---|---|---|
| 核显加速（Metal）、120 Hz 桌面 | ✅ | 零 SDMA 直写翻页（插电/电池 118–119 fps，约 52–55 °C）；通过 `./PostInstall/install_gpu.sh` 一键安装 |
| 硬件视频解码与编码 | ✅ | H.264、HEVC、VP9（仅解码）、AV1；8/10-bit、HDR10；已修复 Chrome / x.com 硬解 |
| macOS OTA 自动恢复保护 | ✅ | `phxboot.sh` 自动备份并在系统更新清空 `PhxGPU` 后自愈恢复 |
| 内屏亮度滑块与夜览（Night Shift） | ✅ | 硬件 LUT 与 DCN 3.5 管线色彩同步已启用 |
| 外接 HDMI（最高 4K60 / 1440p120） | ✅ | 默认关闭；执行 `./PostInstall/install_gpu.sh --with-hdmi` 启用 |
| 休眠（S4）与唤醒 | ✅ | 本机固件无 S3，睡眠强制走 S4；唤醒后约 1 秒重建 GPU |
| CPU 电源管理 | ✅ | 含开机或唤醒后 CPU 停留在 2.0 GHz 的修复 |
| Wi-Fi 6E（WPA2 / WPA3-Personal） | ✅ | 精简 `ForbiddenItlwm 0.7.0-beta.3`，内置 S4 休眠定时器护栏 |
| 蓝牙（唤醒恢复 + Fast-Connect 音频修复） | ✅ | `IntelBluetoothFirmware 2.5.3`（2026-09-23 新固件）+ `BlueToolFixup 2.7.3`（`-btlfxa2dpcheck`） |
| 隔空投送（双向） | ✅ | 已内置 AWDL 默认优化与快速 BLE 发现；建议 5 GHz 149 信道 / 80 MHz |
| 纯无线 Instant Hotspot（连 iPhone 热点） | ✅ | 通过 `BTLEAdvFixup 0.9.12`（`-btleadvlocalkeys -btleadvirklist`）启用 |
| 内置扬声器与麦克风 | ✅ | 需自行编译 `SimpleHDA.kext`（因版权原因未附带；默认禁用确保开箱直接引导） |
| 触控板、USB 输入、键盘 | ✅ | |
| 电池状态、摄像头 | ⚠️ | 驱动已配置，尚未逐项记录测试结果 |
| Fn+F1 / Fn+F2 亮度键 | ⚠️ | 通过 `SSDT-FnKeys` 映射，状态待确认 |
| 3.5 mm 耳机孔 / 耳麦 | ⚠️ | 音频布局中已配置，未测试 |
| HDMI 音频、HDMI 2.1 FRL、USB-C 视频输出 | ❌ | GPU 驱动未实现 |
| 指纹识别 | ❌ | 无 macOS 驱动 |
| 杜比视界 | ❌ | 仅支持 SDR 与 HDR10 |

## 替换三码（GenSMBIOS）

预编译 `EFI/OC/config.plist` 已填入合法的脱敏占位三码，可先直接进入安装器与桌面。**在登录 Apple ID / iCloud 之前**，请使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成 `MacBookPro16,1` 机型三码，替换 `PlatformInfo → Generic` 下的 `SystemSerialNumber`、`MLB`、`SystemUUID` 与 `ROM`。详见 [docs/INSTALL_CN.md](docs/INSTALL_CN.md#3-填写你自己的-smbios)。

## 文档

| 文档 | 内容 |
|---|---|
| [安装指南](docs/INSTALL_CN.md) | BIOS 设置、Release EFI、一键安装核显、SMBIOS、休眠、声卡 |
| [移植指南](docs/PORTING_CN.md) | 通用模板、CPU 核心数、ACPI、boot-args、其他机型的声卡与 Wi-Fi |
| [从源码构建](docs/BUILD_CN.md) | GPU 驱动、修改版 kext、上游 kext、OpenCore |
| [故障排查](docs/TROUBLESHOOTING_CN.md) | 引导问题、显示、HDMI、Wi-Fi/蓝牙、OTA 注意事项、应急恢复 |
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

仓库只包含源码与配置；免编译可直接引导的 `EFI/` 与 `PostInstall/` 辅助脚本在 [Release 压缩包](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases) 中发布。

## 已知问题

- `SimpleHDA.kext` 不能再分发，自行编译前声卡不可用。
- `config.plist` 中的序列号为占位值，替换前切勿登录 Apple 服务。
- Intel AX210 蓝牙固件驻留在芯片片上 RAM，更新 `IntelBluetoothFirmware.kext` 后需执行一次完整关机断电再开机，2026-09-23 新固件才会加载生效。
- 执行 macOS OTA 系统升级前，请先临时移除 `boot-args` 中的 `-btleadv` 及 `-btleadv*` 参数，以免内存修补的 `bluetoothd` 影响更新校验。
- GPU 驱动栈仍是预览版，且只在本机型上测试过。

## 许可

各模块保留各自的许可，详见 [LICENSE](LICENSE) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。`gpu-driver/kernel/PhxAccel/` 与 `gpu-driver/userspace/NVMTLDriver/` 采用 **PolyForm Noncommercial License 1.0.0（仅限非商业用途）**。修改版 kext 遵循其上游许可（GPL-2.0、GPL-3.0、BSD-3-Clause）。仓库不含 Apple 二进制或闭源固件。

## 致谢

NullMoth Systems、StrixArc、nullarc、Cobalt64 与 Mesa、Acidanthera、retropineaple（ForbiddenItlwm）、lshbluesky（IntelBluetoothFirmware）、laobamac（SimpleHDA）、VoodooI2C、corpnewt 以及 AMD-OSX 社区。完整列表见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
