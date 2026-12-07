# 移植到其他 Strix Point 机型

[English](PORTING.md) | 简体中文

适用于机械革命 星耀 14 以外的 AMD Ryzen AI 300 系列（Strix Point，Radeon 880M / 890M）笔记本与 Mini PC。

> [!CAUTION]
> 不要照搬 `efi/board-mechrevo-xingyao-h365/` 中的 ACPI 补丁或 PCI 路径，它们只匹配该主板的固件。请从 [`efi/generic-strix-point/EFI/OC/config.plist`](../efi/generic-strix-point/EFI/OC/config.plist) 开始。

## 1. BIOS

- Secure Boot：Disabled。Fast Boot：Disabled。
- Above 4G Decoding / Re-Size BAR：如有则保持开启。
- UMA Frame Buffer Size：推荐 Auto 或 4 GB。更小的值 GPU 驱动也能处理，但测试较少。

## 2. CPU 核心数

AMD Vanilla 补丁（`Kernel → Patch` 第 0–3 项）必须与 CPU 的**物理**核心数一致，否则 macOS 会在启动时卡住或内核崩溃。

| CPU | 物理核心 | 命令 |
|---|---:|---|
| 8 核 Ryzen AI 7 型号 | 8 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 8` |
| Ryzen AI 9 365 / H 365 | 10 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 10` |
| Ryzen AI 9 HX 370 / HX 375 | 12 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12` |
| 16 核 Zen 5 型号 | 16 | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 16` |

可加 `--dry-run` 预览，或用 `--config path/to/config.plist` 修改其他文件。

## 3. ACPI

模板附带两个对 Strix Point 笔记本通用的 SSDT（`.aml` 二进制，可读源码位于 `ACPI/dsl/`）：

- `SSDT-EC-USBX-LAPTOP`：伪 EC 设备与 USB 供电属性。
- `SSDT-S3-FAKE`：向 macOS 暴露 `_S3` 睡眠状态，以便把睡眠重定向为休眠（需配合 `PhxSleepPolicy.kext`）。

用 [SSDTTime](https://github.com/corpnewt/SSDTTime) 为你自己的固件生成 `SSDT-PLUG-ALT.aml`（各主板处理器命名空间不同），复制到 `EFI/OC/ACPI/` 并在 `ACPI → Add` 中启用。

## 4. SMBIOS 与设备属性

- 用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成 `MacBookPro16,1` 序列号，替换 `PlatformInfo → Generic` 中的占位值。
- 在 `DeviceProperties → Add` 中按你自己的 PCI 路径添加：
  - 无线网卡：`built-in = <01>`（接力与隔空投送需要）。
  - 声卡控制器（`HDEF`）：`layout-id`，4 字节小端数据，例如 layout 21 = `<15000000>`；或在 `boot-args` 中使用 `alcid=XX`。

## 5. kext

模板 `Kernel → Add` 中的条目按来源标注：

- **upstream**：标准 kext，可用 `bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list` 列出（或 `--fetch <目录>` 下载）。
- **build**：由本仓库源码构建：`PhxBringup.kext`（GPU 驱动）以及 [`kexts-custom/`](../kexts-custom/README_CN.md) 中的 kext。
- **self-build**：`SimpleHDA.kext`，见 [SimpleHDA 自编译指南](../kexts-custom/SimpleHDA-guide/README_CN.md)。

## 6. boot-args

模板基线：

```text
acpi=0x01040000 -amfipassbeta ipc_control_port_options=0 phxdebug=1
```

`phxdebug=1` 是 GPU 驱动必需项，切勿删除。可选追加：

| 用途 | 参数 |
|---|---|
| 啰嗦模式与崩溃符号 | `-v keepsyms=1` |
| 音频布局（AppleALC） | `alcid=XX` |
| Intel Wi-Fi 及双向隔空投送（`ForbiddenItlwm` + `BTLEAdvFixup`） | `-btlfxallowanyaddr -btleadv -itlawdlcoexprobe -itlawdliface -itlawdlnativeup -itlawdlcoexrx -itlawdlcoextx -itlawdlcoexmulti -itlawdlcoexdata -itlawdlmitx -itlawdlelicit -itlawdlcaps -itlawdlsvcmerge -itlawdlawsync itlawdlintcoal=4 -itlawdlcoexbatx -itlawdlcoexpeerpause -itlawdlcoexbatrace itlawdltxqueue=4096 itlwm_lqmint=15` |
| 为本地未签名工具放宽 AMFI | `amfi=0x80 amfi_get_out_of_my_way=0x1`（仅在需要时使用，优先使用 `AMFIPass`） |

放宽 AMFI 会降低系统安全性；加载未经 Apple 签名的 GPU 用户态组件需要它。

GPU 驱动的显示相关 boot-args 见 [TROUBLESHOOTING_CN.md](TROUBLESHOOTING_CN.md#gpu-与显示相关-boot-args)。

## 7. OpenCore Quirks

- `Booter → Quirks`：`DevirtualiseMmio`、`RebuildAppleMemoryMap`、`SyncRuntimePermissions`、`DiscardHibernateMap`、`FixupAppleEfiImages` 设为 `true`；`SetupVirtualMap` 设为 `false`。
- `Kernel → Quirks`：`ProvideCurrentCpuInfo`、`DisableLinkeditJettison`（`SimpleHDA` 需要）、`PanicNoKextDump` 设为 `true`。
- 如果在 MMIO 区域很大的 Insyde 或联想固件上卡在 `ExitBootServices`，请使用带 `lenovo-mmio-split` 补丁的 OpenCore，见 [BUILD_CN.md](BUILD_CN.md#4-带-lenovo-mmio-split-补丁的-opencore)。

## 8. GPU 驱动

按[驱动仓库](https://github.com/Shrewdzl/strix-point-radeon-macos)的说明安装 GPU 驱动。其[移植指南](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/PORTING_CN.md)介绍了不同机型之间的差异：UMA 大小、屏幕与背光识别、无内屏 Mini PC、HDMI 端口映射以及 EC。要点：

- HDMI 默认关闭，启用前请先探测端口。
- 除非你的机器使用与参考机型相同的同方 EC，否则**不要**添加 `-phxtongfangec`。

## 9. 声卡

- 在 Windows 或 Linux 下确认声卡芯片（如 ALC256、ALC257、ALC295、ALC287）与子系统 ID，然后设置 `alcid=XX` 或 `layout-id`。
- [`kexts-custom/AppleALC-1D05E004`](../kexts-custom/AppleALC-1D05E004/README_CN.md) 中的修改版 AppleALC **仅**适用于子系统为 `1D05:E004` 的 ALC256，其他机器请使用原版 AppleALC。
- macOS 26 还需要 `SimpleHDA.kext`，见 [SimpleHDA 自编译指南](../kexts-custom/SimpleHDA-guide/README_CN.md)。

## 10. Wi-Fi 与蓝牙

- **Intel AX210 / AX200**：支持。用 [`kexts-custom/`](../kexts-custom/README_CN.md) 中的补丁编译 kext，并在无线网卡 PCI 路径上设置 `built-in = <01>`。隔空投送在 5 GHz（149 信道 / 80 MHz）下效果最好，并建议关闭附近 Mac 的通用控制。
- **MediaTek MT7922 / MT7925、高通**：没有可用的 macOS 26 驱动。如果是 M.2 2230 可拆卸网卡，可换成 Intel AX210；否则使用 USB 网卡并禁用 Intel 相关 kext。

## 11. 睡眠

Strix Point 笔记本通常只支持现代待机（S0ix）。使用 `SSDT-S3-FAKE.aml` + [`PhxSleepPolicy.kext`](../kexts-custom/PhxSleepPolicy/README_CN.md) 把睡眠转为休眠，并设置：

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```
