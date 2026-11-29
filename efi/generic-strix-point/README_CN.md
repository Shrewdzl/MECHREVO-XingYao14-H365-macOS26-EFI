# AMD Strix Point 通用 OpenCore 模板（macOS 26）

[English](README.md) | 简体中文

本模板面向运行 macOS 26 (Tahoe) 的 AMD Ryzen AI 300 系列（**Strix Point**）笔记本与迷你主机，已去除全部 Insyde 主板专用 ACPI 补丁、PCI 设备路径与特定声卡布局覆盖，可作为跨品牌移植的干净起点。

## 快速开始

1. **按物理核数改写 CPU 补丁**（`Kernel -> Patch [00..03]`）：
   ```bash
   python3 scripts/set-cpu-cores.py 10   # 可选 8 / 10 / 12 / 16 物理核
   ```
   建议先附带 `--dry-run` 预览更新后的 `Replace` 字节（`08` / `0A` / `0C` / `10`）。

2. **生成唯一 SMBIOS 三码**：
   使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)（推荐目标机型 `MacBookPro16,1`）替换 `EFI/OC/config.plist` 中 `PlatformInfo -> Generic` 的占位符：
   - `SystemSerialNumber`（`C02XXXXXXXXX`）
   - `MLB`（`C0200000000000000`）
   - `SystemUUID`（`00000000-0000-0000-0000-000000000000`）
   - `ROM`（`<112233445566>`，替换为网卡 MAC 地址或随机 6 字节值）

3. **获取上游 Kext 与 OpenCore 二进制**：
   ```bash
   bash scripts/fetch-thirdparty-kexts.sh --list
   ```
   也可传入 `--fetch <output_dir>` 下载最新上游 GitHub Release 压缩包，并从 `../../gpu-driver/` 与 `../../kexts-custom/` 编译本项目专用 kext。

4. **补充本机 ACPI 与 DeviceProperties**：
   - 保留 `EFI/OC/ACPI/` 中已内置的 `SSDT-EC-USBX-LAPTOP.aml` 与 `SSDT-S3-FAKE.aml`（可读源码位于 `EFI/OC/ACPI/dsl/`）。
   - 使用 [SSDTTime](https://github.com/corpnewt/SSDTTime) 根据你本机 DSDT 处理器命名空间生成 `SSDT-PLUG-ALT.aml` 并加入 `ACPI -> Add`。
   - 在 `DeviceProperties -> Add` 中填写你本机的 PCI 路径：
     - 内置 Wi-Fi 槽位：`built-in = <01>`（原生 Wi-Fi / 接力 / AirDrop 必需）。
     - HDA 音频控制器（`HDEF`）：以 4 字节小端数据写入 `layout-id`（例如 layout `21` = `<15000000>`），或在 `boot-args` 中传入 `alcid=XX`。

## `boot-args` 参考

通用模板在 `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` 中提供极简干净的默认基线：

```text
acpi=0x01040000 -amfipassbeta ipc_control_port_options=0 phxdebug=1
```

> **重要提示（`phxdebug=1` 为必需参数，切勿删除）**：`phxdebug=1` **绝非**普通详细日志开关，而是用户态 GPU 固件加载与初始化工具（`phxwake_fast`、`bringup5.sh`、`mesboot`、`phxhdmi`、`phxgcg`）调用 `PhxBringup` 特权用户态接口（selector 100–116）的必需门控。删除 `phxdebug=1` 将导致 GPU 固件初始化与硬件加速失效。

按你的硬件与排错需求追加以下可选参数：

| 使用场景 | 需追加参数 | 说明 |
|---|---|---|
| 旧版 `PhxBringup` b78 兼容 | `-phxexperimental` | 仅在使用将 Strix Point 路径置于该实验开关后的旧版 `PhxBringup` 时需要 |
| 跑码日志与内核符号化 | `-v`（可选 `keepsyms=1`） | 开启详细启动日志与崩溃符号化（`phxdebug=1` 已包含在上方必需基线中） |
| 声卡布局选择（`AppleALC`） | `alcid=XX` | 将 `XX` 替换为本机声卡支持的 layout ID（例如 ALC256 `1D05:E004` 使用 `alcid=21`） |
| Intel Wi-Fi + 双向 AirDrop（`ForbiddenItlwm` + `BTLEAdvFixup`） | `-btlfxallowanyaddr -btleadv -itlawdlcoexprobe -itlawdliface -itlawdlnativeup -itlawdlcoexrx -itlawdlcoextx -itlawdlcoexmulti -itlawdlcoexdata -itlawdlmitx -itlawdlelicit -itlawdlcaps -itlawdlsvcmerge -itlawdlawsync itlawdlintcoal=4 -itlawdlcoexbatx -itlawdlcoexpeerpause -itlawdlcoexbatrace itlawdltxqueue=4096 itlwm_lqmint=15` | 需搭配 `ForbiddenItlwm.kext`、`BTLEAdvFixup.kext`、`BlueToolFixup.kext` 与 `IntelBluetoothFirmware.kext`（详见 [../../kexts-custom/ForbiddenItlwm-r149/README_CN.md](../../kexts-custom/ForbiddenItlwm-r149/README_CN.md)） |
| 放宽未签名测试二进制的 AMFI 校验 | `amfi=0x80 amfi_get_out_of_my_way=0x1` | 仅在本地未签名测试工具确有需要时使用；日常强烈优先使用 `AMFIPass.kext` 搭配 `-amfipassbeta` |

## Kext 清单（`Kernel -> Add`）

所有已禁用或过时的条目（`IntelBTPatcher.kext`、`AirportItlwm-Tahoe.kext`、`itlwm.kext`）均已清除。`config.plist` 中保留的每一项均已标注来源：

- **`[upstream]`**：列于 `scripts/fetch-thirdparty-kexts.sh` 的标准上游开源 kext。
- **`[build]`**：从 `../../gpu-driver/`（`PhxBringup.kext`）与 `../../kexts-custom/`（`PhxSleepPolicy.kext`、`ItlXhciKick.kext`、`ForbiddenItlwm.kext`、`BTLEAdvFixup.kext`、`IntelBluetoothFirmware.kext`、可选 `AppleALC-1D05E004`）源码或上游+补丁本地构建。
- **`[self-build]`**：`SimpleHDA.kext` 须由用户参照 [../../kexts-custom/SimpleHDA-guide/README_CN.md](../../kexts-custom/SimpleHDA-guide/README_CN.md) 在本机合规自建。

## Strix Point 平台 OpenCore 引导要点

- `Booter -> Quirks`：`DevirtualiseMmio = true`、`RebuildAppleMemoryMap = true`、`SyncRuntimePermissions = true`、`SetupVirtualMap = false`、`DiscardHibernateMap = true`、`FixupAppleEfiImages = true`。
- `Kernel -> Quirks`：`ProvideCurrentCpuInfo = true`、`DisableLinkeditJettison = true`（`SimpleHDA` 必需）、`PanicNoKextDump = true`。
- 若你的 Insyde / Lenovo / OEM UEFI 固件暴露超大连续 MMIO 区间导致开启 `DevirtualiseMmio` 后卡在 `EXIT_BS`，请使用带 `lenovo-mmio-split` 补丁的 OpenCore（详见 [../board-mechrevo-xingyao-h365/README_CN.md](../board-mechrevo-xingyao-h365/README_CN.md)）。
