# 参考机型配置：MECHREVO 星耀（Ryzen AI 9 H 365 / Strix Point）

[English](README.md) | 简体中文

面向运行 macOS 26 (Tahoe) 的 MECHREVO 星耀 / WUJIE15XA 同类笔记本的完整隐私脱敏 OpenCore 参考配置与 ACPI 表集合。

> **同机型免编译 EFI 下载（GitHub Releases `v1.0-preview`）**：
> 如果你的机型与参考机完全一致（**机械革命 星耀 14 / Ryzen AI 9 H 365**），无需手动编译 OpenCore 或任何 kext，可直接前往 [GitHub Releases (`v1.0-preview`)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases/tag/v1.0-preview) 下载 `EFI-mechrevo-xingyao14-h365-v1.0-preview.zip`：
> 1. 解压并将 `EFI/` 拷贝至 ESP 分区，使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)（`MacBookPro16,1`）替换 `EFI/OC/config.plist` 中的个人三码占位符（包内因 Apple 版权排除 `SimpleHDA.kext` 且已默认设为 `Enabled = False`，可直接引导不报错）。
> 2. 引导进入 macOS 26 后（已预置可移植版 `PhxBringup.kext 1.0.83`），前往 [Shrewdzl/strix-point-radeon-macos Releases (`v1.0-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 运行 `sudo ./install.sh` 一键部署 Radeon 880M Metal 4 + VCN 4.0.5 核显驱动，再按下方 `pmset` 命令开启 S4 休眠。
> *（本 Git 源码仓不存放任何二进制文件，开箱即用二进制包统一通过 GitHub Releases 分发。）*

## 已验证硬件基线

| 子系统 | 硬件 / 标识 | 驱动 / 配置 |
|---|---|---|
| CPU | AMD Ryzen AI 9 H 365（10C/20T，Strix Point，Zen 5） | AMD Vanilla `Kernel -> Patch [00..03]` 设为 `0x0A`（10 物理核），`RestrictEvents` `revcpuname` |
| 核显（iGPU） | AMD Radeon 880M（RDNA 3.5 / Strix Point） | `PhxBringup.kext`（由 `../../gpu-driver/` 构建） |
| 固件 | InsydeH2O UEFI（仅支持 Modern Standby / S0ix） | 含 `lenovo-mmio-split` 的定制 OpenCore、4 项 Insyde ACPI 补丁 + 5 份 SSDT |
| 音频 | AMD FCH Azalia `1022:15e3` + Realtek ALC256 (`1D05:E004`) | `AppleALC.kext`（`kexts-custom/AppleALC-1D05E004`，`alcid=21`，`layout-id=<15000000>`）+ 本地自建 `SimpleHDA.kext` |
| Wi-Fi | Intel AX210 (`8086:2725`)，路径 `PciRoot(0x0)/Pci(0x2,0x3)/Pci(0x0,0x0)` | `ForbiddenItlwm.kext`（`kexts-custom/ForbiddenItlwm-r149`），`built-in=<01>` |
| 蓝牙 | Intel AX210 BT (`8087:0032`) | `BlueToolFixup.kext` + `IntelBluetoothFirmware.kext`（`kexts-custom/IntelBluetoothFirmware-r128`）+ `BTLEAdvFixup.kext` |
| 触控板 | Goodix GXTP5100 (`\_SB.I2CA.TPDG`)，挂载于 `AMDI0030` GPIO pin 8 | `VoodooI2C.kext` + `VoodooGPIO.kext` + `VoodooI2CHID.kext` + `VoodooInput.kext` |
| USB / 输入 | AMD Strix Point xHCI + 内置 UVC 摄像头（`XHC0.RHUB.PRT3`） | `ItlXhciKick.kext`（`kexts-custom/ItlXhciKick`）+ `_UPC` ACPI 补丁 |
| 睡眠 / 休眠 | 固件无 S3（隐藏 `_S3`） | `SSDT-S3-FAKE.aml` + `PhxSleepPolicy.kext`（`kexts-custom/PhxSleepPolicy`）+ `pmset -a hibernatemode 25` |

## 包含文件说明

- `config.plist`：完整脱敏参考配置（`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 与 `DefaultVolume` 均已替换为占位符；已移除 `-v`、`keepsyms=1` 以及禁用的旧版 kext 条目）。**`phxdebug=1` 为刻意保留的必需参数，切勿删除**：它不是普通日志开关，而是用户态 GPU 固件/启动加载器（`phxwake_fast`、`bringup5.sh`、`mesboot`、`phxhdmi`、`phxgcg`）调用 `PhxBringup` 特权接口（selector 100–116）的必需开关。
- `ACPI/*.aml` 与 `ACPI/dsl/*.dsl`：
  1. `SSDT-EC-USBX-LAPTOP`：虚拟嵌入式控制器（Fake EC）与 USBX 电源属性。
  2. `SSDT-PLUG-ALT`：供 macOS 电源管理使用的处理器对象声明（`CPUR` / `PLUG-ALT`）。
  3. `SSDT-ALIB`：配合 `ALIB -> XLIB` 更名补丁的封装表，修复 `ALIB(1, 0x0C)` 的 `AE_AML_NO_RETURN_VALUE` 报错。
  4. `SSDT-FnKeys`：将更名为 `XQ0A`/`XQ0B` 的 EC `_Q0A`/`_Q0B` 映射至 `KBC0`，实现 Fn+F1/F2 亮度快捷键与 F10 Insert `RMCF` 处理。
  5. `SSDT-S3-FAKE`：在 Darwin 环境下暴露 `_S3`，使 macOS 能够干净触发 `PhxSleepPolicy` 的 S4 休眠流程。

## Insyde BIOS `ACPI -> Patch` 摘要

1. `ALIB -> XLIB`（作用于 AMD ALIB SSDT，配合 `SSDT-ALIB.aml`）。
2. 启用 `XHC0.RHUB.PRT3._UPC`（`Zero -> One`），确保内置 UVC 摄像头在 macOS 下可见。
3. `EC0._Q0A -> XQ0A`（Fn+F1 降低亮度，配合 `SSDT-FnKeys.aml`）。
4. `EC0._Q0B -> XQ0B`（Fn+F2 提高亮度，配合 `SSDT-FnKeys.aml`）。

> **警告**：上述 4 项二进制 ACPI 补丁严格绑定本机型的 Insyde DSDT/SSDT 布局。请**不要**盲目照搬到其他品牌主板，其他机型请从 [../generic-strix-point/README_CN.md](../generic-strix-point/README_CN.md) 起步。

## 定制 OpenCore `lenovo-mmio-split` 补丁

在部分 Strix Point / Insyde 笔记本上，UEFI 内存映射会将关键寄存器与可去虚拟化 MMIO 合并为一个超大连续运行时 MMIO 区间，导致原版 OpenCore 的 `DevirtualiseMmio` 在 `ExitBootServices` 阶段卡死或失败。

- 编译 OpenCorePkg 时对 `OpenRuntime` / `OcAppleBootPolicy` 的 MMIO 去虚拟化逻辑应用 `lenovo-mmio-split` 补丁，将超大 MMIO 描述符干净拆分，避免部分解除映射或整段跳过。
- 保持 `config.plist` 中已配置的 `Booter -> Quirks -> DevirtualiseMmio = true`、`RebuildAppleMemoryMap = true`、`SyncRuntimePermissions = true`、`SetupVirtualMap = false` 以及 `DiscardHibernateMap = true`。

## 推荐 BIOS 设置

- **Secure Boot**：Disabled
- **Fast Boot**：Disabled
- **UMA Frame Buffer Size**：Auto / 4 GB（如有更大选项亦可选用，以提升核显稳定性）
- **SVM / Virtualization**：Enabled（可选；与 OpenCore 中的 `EnableVmx = false` 不冲突）
- **Wake on USB / Modern Standby**：保持默认；通过以下命令配置 macOS S4 休眠：
  ```bash
  sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
  ```

## 首次引导前准备

1. 使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 为 `PlatformInfo -> Generic` 生成唯一的 `SystemSerialNumber`、`MLB`、`SystemUUID` 与 `ROM`。
2. 运行 `../generic-strix-point/scripts/fetch-thirdparty-kexts.sh` 拉取上游 kext，并补充你从 `../../gpu-driver/` 与 `../../kexts-custom/` 本地构建的 kext 至 `EFI/OC/Kexts/`。
3. 参照 [../../kexts-custom/SimpleHDA-guide/README_CN.md](../../kexts-custom/SimpleHDA-guide/README_CN.md) 使用合法获取的 Apple KDK 本地构建 `SimpleHDA.kext` 并安装 `AppleHDAHALPlugIn.bundle`（本仓库不分发任何 Apple 闭源二进制）。
