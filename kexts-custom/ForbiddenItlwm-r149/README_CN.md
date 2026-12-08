# ForbiddenItlwm 与 BTLEAdvFixup 补丁（macOS 26 Wi-Fi 与隔空投送）

[English](README.md) | 简体中文

| | |
|---|---|
| 上游 | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) `v0.7.0-beta.3`（`5271d05e224987004f71fce303347aa3597f203f`） |
| 许可 | GPL-2.0（见 `LICENSE`） |
| 补丁 | `patch_v0.7.0-beta.3.diff` |

不包含任何预编译二进制或 Intel 固件。

## 修改内容

- `ForbiddenItlwm/*`、`itlwm/hal_iwx/ItlIwx.cpp`：S4 休眠/唤醒全定时器与工作队列护栏，覆盖全部 AWDL / MCC / RFKILL 定时器、`systq` 任务、`itlAwStartTimer` 以及多 peer 暂存队列清理（`ItlAWDLInterface::quiesceForSleep()`）。
- `BTLEAdvFixup/*`（`0.9.12`）：移除 macOS 26.7.2（`25G332`）上的 `extendedConnectionFind2672` 误命中规则，保留准确的 2673 规则集、快速 BLE 发现与纯无线 Instant Hotspot（`-btleadvlocalkeys -btleadvirklist`）；部署目标设为 macOS 10.15 以干净链接 macOS 26 内核集合。
- `tools/*`：macOS 10.15 链接参数与 MacKernelSDK universal 库路径支持。

## 构建

需要 Command Line Tools、Python 3、[MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) 与 Lilu SDK 头文件。

```bash
git clone https://github.com/retropineaple/ForbiddenItlwm.git
cd ForbiddenItlwm
git checkout 5271d05
git apply /path/to/patch_v0.7.0-beta.3.diff
python3 tools/build.py --target tahoe --mac-kernel-sdk /path/to/MacKernelSDK
python3 tools/build_btleadv.py --mac-kernel-sdk /path/to/MacKernelSDK --lilu-sdk /path/to/Lilu.kext/Contents/Resources
```

## 使用

- 与 `BlueToolFixup.kext`（`2.7.3+`，含 `-btlfxa2dpcheck`）和 `IntelBluetoothFirmware.kext` 配合使用，并在无线网卡 PCI 路径上设置 `built-in = <01>`。
- `Kernel → Add` 加载顺序：`Lilu` → `BlueToolFixup` → `IntelBluetoothFirmware` → `BTLEAdvFixup` → `ForbiddenItlwm`。
- 添加 [docs/PORTING_CN.md](../../docs/PORTING_CN.md#6-boot-args) 中列出的精简启动参数（`keepsyms=1 -btlfxallowanyaddr -btlfxa2dpcheck -btleadv itlwm_lqmint=15 -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist -itlwmwpa3`）。
- 不要同时安装 OpenCore Legacy Patcher 的 Wi-Fi root 补丁。
