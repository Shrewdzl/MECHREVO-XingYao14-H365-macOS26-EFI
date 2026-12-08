# 故障排查

[English](TROUBLESHOOTING.md) | 简体中文

每次修改 `config.plist` 或更换 kext，都先在 U 盘上测试，并在 U 盘上保留一份可正常引导的 EFI。

## 引导问题

| 现象 | 处理方法 |
|---|---|
| 非参考机型启动早期卡住或内核崩溃 | 检查 CPU 核心数补丁（[PORTING_CN.md](PORTING_CN.md#2-cpu-核心数)）与 `SSDT-PLUG-ALT` |
| 卡在 `ExitBootServices` | 使用 Release EFI 中的 OpenCore，并保持 `DevirtualiseMmio = true`、`SetupVirtualMap = false` |
| 加载 GPU 驱动时内核崩溃 | 用 `-v keepsyms=1 -phxbringupoff -phxfboff` 启动一次；若能进入软件渲染桌面，说明基础 EFI 正常 |
| 内屏黑屏或花屏 | 加 `-strixfboff`；若画面恢复，去掉它后依次单独尝试 `-strixsdr`、`-strix8bit`、`-strix60` |
| 插入 HDMI 后卡顿或无信号 | 加 `-strixnoext`，再探测 HDMI 端口（见驱动[移植指南](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/PORTING_CN.md)） |
| 没有声音 | 需自行编译、添加并启用 `SimpleHDA.kext`；检查 `alcid` |

## GPU 与显示相关 boot-args

| 参数 | 作用 |
|---|---|
| `phxdebug=1` | GPU 驱动必需，切勿删除 |
| `-phxbringupoff` | 关闭 GPU 初始化（软件渲染桌面） |
| `-phxfboff` | 关闭驱动的全部帧缓冲 |
| `-strixfboff` | 不加载 `StrixAMDFB`，回退到固件帧缓冲 |
| `-strixsdr` / `strixhdr=4` | 关闭 HDR / 强制 HDR10 管线 |
| `-strix8bit` / `-strix10bit` | 强制 8-bit / 10-bit 色深 |
| `-strix60` | 内屏锁定 60 Hz |
| `-strixbuiltin` / `-strixextonly` | 将主显示器视为内建 / 仅使用外接显示器 |
| `-strixnoext` | 关闭外接 HDMI |
| `-shdaoff` | 不修改 `config.plist` 即可禁用 `SimpleHDA` |

完整列表与应急开关文件见驱动的[故障排查指南](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/TROUBLESHOOTING_CN.md)。

## Wi-Fi、蓝牙与隔空投送

- 不要同时安装 OpenCore Legacy Patcher 的 Wi-Fi root 补丁与 `ForbiddenItlwm`。
- 不要同时启用 `IntelBTPatcher.kext` 与 `BTLEAdvFixup.kext`。
- 隔空投送优先使用 5 GHz 网络（149 信道 / 80 MHz）；传输卡住时可关闭附近 Mac 的通用控制。
- **更新 Intel 蓝牙固件后需冷关机断电一次**：Intel AX210 蓝牙固件驻留在片上 RAM，热重启不会刷新；更新 `IntelBluetoothFirmware.kext` 后请完整关机断电再开机。
- **Apple Watch 批准 `sudo`（`pam_watchid`）冲突**：若开启纯无线 Instant Hotspot 后 Apple Watch 批准 `sudo` 失效，可从 `boot-args` 中移除 `-btleadvlocalkeys` 与 `-btleadvirklist`。
- **执行 macOS OTA 系统升级前**：请先临时移除 `boot-args` 中的 `-btleadv` 及 `-btleadv*`，避免内存修补的 `bluetoothd` 导致更新校验失败；更新完成后，若系统清空了 `PhxGPU`，`phxboot.sh` 会自动从本地备份恢复。
- **一键自检**：运行 Release 包内的 `./PostInstall/check_system.sh`，可输出不含隐私信息的核显/Metal/VCN/Wi-Fi/AWDL/蓝牙/休眠状态汇总。

## 睡眠

- 运行 `pmset -g`，确认 `hibernatemode` 为 `25`。
- `SSDT-S3-FAKE.aml` 与 `PhxSleepPolicy.kext` 都必须启用；`PhxSleepPolicy.kext` 应紧跟在 `Lilu.kext` 之后加载。
