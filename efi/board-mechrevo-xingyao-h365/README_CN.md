# 板级参考：机械革命 星耀 14（Ryzen AI 9 H 365）

[English](README.md) | 简体中文

本机型的 OpenCore 配置与 ACPI 表（源码形式）。需要可直接引导的 EFI 请使用 [Release 压缩包](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases)，并按 [docs/INSTALL_CN.md](../../docs/INSTALL_CN.md) 操作。

## 文件

| 文件 | 用途 |
|---|---|
| `config.plist` | 完整配置。序列号、`ROM` 与 `DefaultVolume` 为占位值 |
| `ACPI/SSDT-EC-USBX-LAPTOP.aml` | 伪 EC 与 USB 供电属性 |
| `ACPI/SSDT-PLUG-ALT.aml` | 供 macOS 电源管理使用的处理器对象 |
| `ACPI/SSDT-ALIB.aml` | AMD `ALIB` 方法的包装（配合 `ALIB → XLIB` 重命名），避免 `ALIB(1, 0x0C)` 的 ACPI 错误 |
| `ACPI/SSDT-FnKeys.aml` | 将 EC 查询 `_Q0A` / `_Q0B`（Fn+F1 / Fn+F2）映射为亮度键 |
| `ACPI/SSDT-S3-FAKE.aml` | 向 macOS 暴露 `_S3`，由 `PhxSleepPolicy.kext` 把睡眠转为休眠 |
| `ACPI/dsl/*.dsl` | 各表的可读源码 |

## ACPI 补丁（`ACPI → Patch`）

1. AMD ALIB 表中的 `ALIB → XLIB`（配合 `SSDT-ALIB`）。
2. `XHC0.RHUB.PRT3._UPC`：`Zero → One`，使内置摄像头所在端口对 macOS 可见。
3. `EC0._Q0A → XQ0A`（Fn+F1，配合 `SSDT-FnKeys`）。
4. `EC0._Q0B → XQ0B`（Fn+F2，配合 `SSDT-FnKeys`）。

> [!WARNING]
> 这些补丁与本主板的 Insyde 固件逐字节对应，请勿用于其他机型；其他机型请从 [`../generic-strix-point/`](../generic-strix-point/README_CN.md) 开始。

## 设备说明

| 设备 | 配置 |
|---|---|
| CPU | AMD Vanilla `Kernel → Patch` 第 0–3 项设为 10 核（`0x0A`）；`RestrictEvents` 用于显示 CPU 名称 |
| 声卡 | `layout-id = <15000000>`（layout 21）/ `alcid=21`，修改版 `AppleALC`。本 `config.plist` 与 Release EFI 中 `SimpleHDA.kext` 均默认**禁用**以确保开箱直接引导；放入自行编译的 `SimpleHDA.kext` 后再将 `Enabled` 设为 `true` |
| Wi-Fi | Intel AX210，路径 `PciRoot(0x0)/Pci(0x2,0x3)/Pci(0x0,0x0)`，`built-in = <01>` |
| 触控板 | Goodix GXTP5100（`\_SB.I2CA.TPDG`），`AMDI0030` GPIO 引脚 8 |
| 睡眠 | 固件无 S3；`SSDT-S3-FAKE` + `PhxSleepPolicy.kext` + `hibernatemode 25` |

## Booter Quirks

本固件需要带 `lenovo-mmio-split` 补丁的 OpenCore（见 [docs/BUILD_CN.md](../../docs/BUILD_CN.md#4-带-lenovo-mmio-split-补丁的-opencore)），并配合 `DevirtualiseMmio = true`、`RebuildAppleMemoryMap = true`、`SyncRuntimePermissions = true`、`SetupVirtualMap = false`、`DiscardHibernateMap = true`。
