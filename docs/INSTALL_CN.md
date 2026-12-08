# 安装指南（机械革命 星耀 14）

[English](INSTALL.md) | 简体中文

本文仅适用于 **机械革命 星耀 14（Ryzen AI 9 H 365）**。其他机型请看 [PORTING_CN.md](PORTING_CN.md)。

## 1. BIOS 设置

| 选项 | 值 |
|---|---|
| Secure Boot | Disabled |
| Fast Boot | Disabled |
| UMA Frame Buffer Size | Auto 或 4 GB |
| SVM / 虚拟化 | 可选（与 EFI 不冲突） |

## 2. 下载并校验 EFI

从 [Releases](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases) 下载 zip 与 `.sha256` 文件：

```bash
shasum -a 256 -c EFI-mechrevo-xingyao14-h365-v1.1-preview.zip.sha256
unzip EFI-mechrevo-xingyao14-h365-v1.1-preview.zip
cd EFI-mechrevo-xingyao14-h365-v1.1-preview
shasum -a 256 -c SHA256SUMS.txt
```

压缩包内含打了 `lenovo-mmio-split` 补丁的 OpenCore、5 个板级 SSDT、`PhxBringup.kext`（`1.0.83`）、新版无线/蓝牙 kext（`ForbiddenItlwm 0.7.0-beta.3`、`BTLEAdvFixup 0.9.12`、`BlueToolFixup 2.7.3`、`IntelBluetoothFirmware 2.5.3` 含 2026-09-23 AX210 固件）以及 `PostInstall/` 辅助脚本。`SimpleHDA.kext` 未附带且在 `config.plist` 中默认禁用，开箱即可直接引导。

## 3. 填写你自己的 SMBIOS

预编译 `EFI/OC/config.plist` 已填入合法的脱敏占位值，你可以先直接引导进安装器与桌面。在登录 iCloud 或 App Store 之前，请用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 生成 `MacBookPro16,1` 的唯一序列号，替换 `EFI/OC/config.plist → PlatformInfo → Generic` 中的占位值：

| 键 | 占位值 |
|---|---|
| `SystemSerialNumber` | `C02XXXXXXXXX` |
| `MLB` | `C0200000000000000` |
| `SystemUUID` | `00000000-0000-0000-0000-000000000000` |
| `ROM` | `112233445566`（换成你自己的 6 字节值） |

不要用占位值登录 iCloud 或 App Store。

> [!IMPORTANT]
> 保留 `boot-args` 中的 `phxdebug=1` 与 `-phxtongfangec`。`phxdebug=1` 是启动 GPU 的必需项；`-phxtongfangec` 让 GPU 驱动通过本机 EC 跟随性能模式。

## 4. 引导并安装 macOS

将 `EFI` 文件夹复制到 U 盘（确认可以引导后再复制到内置 EFI 分区），按常规流程安装 macOS 26。

## 5. 安装 GPU 驱动

本 EFI 已包含 `PhxBringup.kext` 及所需的 OpenCore 设置。首次进入 macOS 后，在解压后的目录打开终端执行一键脚本：

```bash
./PostInstall/install_gpu.sh
```

脚本会自动检测当前目录与 `~/Downloads/` 下是否已有 `strix-point-radeon-macos-v1.1-preview.tar.gz`，没有时自动从 [strix-point-radeon-macos Releases (`v1.1-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 下载压缩包与 `.sha256`，强制校验后安装核显驱动并配置 S4 休眠。如需启用 HDMI 外接输出请追加 `--with-hdmi`；离线安装可使用 `--pkg /路径/strix-point-radeon-macos-v1.1-preview.tar.gz`。

手动等价命令：

```bash
shasum -a 256 -c strix-point-radeon-macos-v1.1-preview.tar.gz.sha256
tar -xzf strix-point-radeon-macos-v1.1-preview.tar.gz
cd strix-point-radeon-macos-v1.1-preview
sudo ./install.sh
```

完成后重启（若本次也更新了 `IntelBluetoothFirmware.kext`，请完整关机断电一次再开机以刷入 2026-09-23 AX210 新固件）。重启后可用一条命令完成全量自检：

```bash
./PostInstall/check_system.sh
```

更多参数见[驱动安装指南](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/INSTALL_CN.md)。

## 6. 开启休眠

本机没有 S3 睡眠，EFI 会把睡眠强制转为休眠（S4），macOS 端需相应设置：

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```

## 7. 可选：扬声器与麦克风

1. 按 [kexts-custom/SimpleHDA-guide](../kexts-custom/SimpleHDA-guide/README_CN.md) 自行编译 `SimpleHDA.kext` 并获取 `AppleHDAHALPlugIn.bundle`。
2. 将 `SimpleHDA.kext` 复制到 `EFI/OC/Kexts/`，并把 `config.plist → Kernel → Add` 中对应条目设为 `Enabled = true`。
3. 将 `AppleHDAHALPlugIn.bundle` 安装到 `/Library/Audio/Plug-Ins/HAL/` 后重启。

## 本 EFI 的 boot-args

| 参数 | 用途 |
|---|---|
| `keepsyms=1` | 保留崩溃符号并保障 `BTLEAdvFixup` 共享 APFS 验签还原 hook |
| `phxdebug=1` | GPU 驱动必需 |
| `-phxtongfangec` | 允许 GPU 驱动读取本机 EC |
| `-amfipassbeta ipc_control_port_options=0` | macOS 26 上 `AMFIPass` 所需 |
| `amfi=0x80 amfi_get_out_of_my_way=0x1` | 放宽 AMFI 检查（通用模板不使用） |
| `alcid=21` | ALC256 `1D05:E004` 的音频布局 |
| `-btlfxallowanyaddr -btlfxa2dpcheck` | Intel 蓝牙启用 + `BlueToolFixup 2.7.3` Fast-Connect A2DP 音频修复 |
| `-btleadv itlwm_lqmint=15 -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist -itlwmwpa3` | `ForbiddenItlwm 0.7.0-beta.3` + `BTLEAdvFixup 0.9.12`（AWDL/隔空投送已默认内置、快速 BLE 发现、纯无线 Instant Hotspot、WPA3-Personal） |

放宽 AMFI 会降低系统安全性；这里需要它来加载未经 Apple 签名的 GPU 用户态组件。

遇到问题请看 [TROUBLESHOOTING_CN.md](TROUBLESHOOTING_CN.md)。
