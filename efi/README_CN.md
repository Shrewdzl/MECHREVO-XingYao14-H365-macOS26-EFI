# Strix Point macOS 26 OpenCore EFI 配置

[English](README.md) | 简体中文

本目录为运行 macOS 26 (Tahoe) 的 AMD Ryzen AI 300 系列（**Strix Point**，Zen 5 / RDNA 3.5）笔记本提供双层、已做隐私脱敏的 OpenCore 配置架构：

| 层级 | 目录 | 用途 |
|---|---|---|
| Layer 1（通用模板） | `generic-strix-point/` | 去主板硬编码的通用 Strix Point OpenCore 模板（`config.plist`、通用 SSDT、CPU 物理核数改写脚本、上游 kext 清单，详见 [generic-strix-point/README_CN.md](generic-strix-point/README_CN.md)） |
| Layer 3（参考机型） | `board-mechrevo-xingyao-h365/` | 面向 MECHREVO 星耀 / WUJIE15XA 同类机型（Ryzen AI 9 H 365 10C/20T、Radeon 880M、Insyde BIOS、ALC256 `1D05:E004`、Intel AX210）的完整脱敏参考配置（详见 [board-mechrevo-xingyao-h365/README_CN.md](board-mechrevo-xingyao-h365/README_CN.md)） |

## 合规与隐私保障

- 全部 SMBIOS 标识（`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM`）与 `Misc -> Boot -> DefaultVolume` 均已替换为占位符（`C02XXXXXXXXX`、`C0200000000000000`、`00000000-0000-0000-0000-000000000000`、`112233445566`、`LastBootedVolume`）。登录 Apple 服务前请务必使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成唯一三码。
- 仓库不包含任何 Apple 闭源二进制（`SimpleHDA.kext` 编译产物、`AppleHDAHALPlugIn.bundle`）或 Intel/AMD 闭源固件文件。
- 每一份 `.aml` 表均在 `ACPI/dsl/` 下配有反编译后的可读 `.dsl` 源码。
