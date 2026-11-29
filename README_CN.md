# 机械革命 星耀 14（Ryzen AI 9 H 365）macOS 26 OpenCore EFI

[English](README.md) | 简体中文

> **AI 生成声明**：本项目代码由 **Gemini4neon** 和 **Claude Opus 5.5** 生成；本仓库的 GitHub 说明文档由 **Gemini4neon** 生成。

面向 **机械革命 星耀 14（AMD Ryzen AI 9 H 365 / Radeon 880M）** 的 **macOS 26 (Tahoe)** OpenCore EFI、外设补丁集合与开源核显驱动栈，并同步提供跨品牌通用模板与移植指南，供其他 **AMD Ryzen AI 9 / Strix Point（Radeon 880M / 890M，RDNA 3.5 GFX1150）** 笔记本与迷你主机参考适配。

> **同机型免编译 EFI 下载（机械革命 星耀 14 / Ryzen AI 9 H 365）**：可直接前往 [GitHub Releases (`v1.0-preview`)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases/tag/v1.0-preview) 下载开箱即用、全量隐私脱敏的 `EFI-mechrevo-xingyao14-h365-v1.0-preview.zip`（内置 `lenovo-mmio-split` 定制 OpenCore、5 份板级 SSDT、可移植版 `PhxBringup 1.0.83` 与全部开源预编译 kext；`SimpleHDA.kext` 因 Apple 版权排除并默认关闭）。**两步上手**：① 拷贝 `EFI/` 至 ESP 并用 GenSMBIOS（`MacBookPro16,1`）填入个人三码；② 进系统后从 [Shrewdzl/strix-point-radeon-macos Releases (`v1.0-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 运行 `sudo ./install.sh` 一键部署 Radeon 880M Metal 4 + VCN 4.0.5 核显驱动。

> **只想给其他品牌 Strix Point 机型安装核显驱动？** 请直达独立核显仓 [Shrewdzl/strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)（含开箱即用的 [GitHub Releases 预编译包](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 与一键安装脚本）。**实测范围说明**：本机已实测验证开源 EFI、`PhxBringup 1.0.83`（r156 终版：WB GTT Fence、OTG0 VBL 门控、VCN 空闲 BAR0 清零、三模式四档自适应 DVFS 与 VCN 4.0.5 硬编/硬解，22/22 + 29/29 全通）、RADV 去 `BO_HANDLES` 补丁与 CPPC 防锁频修复，`StrixAMDFB 1.9.0` / `PhxAccel` 跨机型泛化补丁已完成编译自检，欢迎多机型实测反馈。

> **重要许可提示**：本仓库采用**分模块多许可模型**。其中 `gpu-driver/kernel/PhxAccel/` 与 `gpu-driver/userspace/NVMTLDriver/` 严格受 **PolyForm Noncommercial License 1.0.0** 约束（禁止任何商业用途），其余模块分别适用 MIT / GPL-2.0 / GPL-3.0 / BSD-3-Clause。详见 [LICENSE](LICENSE) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 核心亮点（基于实机验证）

- **Radeon 880M / 890M Metal 4 硬件加速与高刷桌面**：
  - 跨品牌去硬编码核显驱动栈：`PhxBringup 1.0.83-portable` + `StrixAMDFB 1.9.0-portable` + `PhxAccel r153-portable` + `NVMTLDriver r148`（搭配开启 `-Dvideo-codecs=all` 与 r156 Darwin `BO_HANDLES` 跳过优化的 Mesa/RADV 补丁集，`cs_submit` 自采样 `-86.7%`、含子调用 `-59.7%`）。
  - 120Hz 高刷新率流畅桌面（参考机型实测 `bench141 dock` 114.0–117.2 fps / 97.4–98.6% 1 拍率，`gpuwait` 1.71 ms），支持 `512 MiB / 1 GiB / 2 GiB / 4 GiB+` 动态 UMA 显存与自动 TMR 分配，按宿主物理内存自动缩放显存池。
  - 自动读取 eDP EDID 与刷新率边界保护（防超频），支持 OLED / VESA AUX / PWM 三档背光自动探测与 MiniPC 无内屏自动识别。
- **r156 零热点内核优化与三模式四档自适应 DVFS（`PhxBringup 1.0.83`）**：
  - **WB GTT Fence + OTG0 VBL 优先门控 + VCN 空闲 BAR0 清零**：GFX/Compute/SDMA 队列改用 VMID0 GART 末槽（`32767`）WB Snooped 栅栏（支持 S4 自动重绑与 VRAM 回退），DCN 3.5 OTG0 VBL 关键窗口优先保障 WindowServer（非 Strix 机型自动回退 `lastScanoutPipe0Abs` 相位估算），VCN 空闲 `head==tail` 跳过 BAR0 读取（`debug.phxvcn_bar0_skips`）；3s `dtrace` 实测 `PhxBringup::queueFence` 由 `100` 降至 `0`、整颗 kext 非空闲采样 `0`。
  - **三模式四档自适应 CPU/GPU DVFS**：内置 Tier 0 静置 / Tier 1 轻动画 / Tier 2 重合成 / Tier 3 持续 3D（默认 `min_frames=6`、`min_wait_us=800`、`t2_wait_us=2800`、`t2_dw=2500`，支持 Tier 3 `SetSoftMaxGfxClk` 恢复）；平衡模式静置 31.7 fps 脉动 100% 过滤稳停 Tier 0（`8.89 W` / `46–49°C`），`dock` 切入 Tier 1（`17.4–19.1 W`），大窗 `finder` 稳锁 Tier 2（`94.6 fps` / `17.9–20.4 W`），停手 `<= 1.0s` 干净回落 Tier 0；非 TongFang 机型未加 `-phxtongfangec` 时零 EC MMIO 触碰并安全默认均衡档（`ecMode=1`）。
- **VCN 4.0.5 全硬件视频编码 + 四格式硬件解码全覆盖**：
  - **硬件编码（`StrixVCNEncoder` + `PhxBringup 1.0.83` + RADV `-Dvideo-codecs=all`）**：打通 **H.264（最高 4K `4096×2160`）/ HEVC（8/10-bit 最高 8K）/ AV1（8/10-bit 最高 8K）** 硬件编码，原生 VideoToolbox、FFmpeg 与 VideoProc Converter AI（`-allow_sw 0`）全数通过，零环境变量注入 29/29 实机验收全绿。
  - **硬件解码（`StrixVCNDecoder` + `libvcnvt`）**：覆盖 **H.264 / HEVC（8/10-bit HDR10）/ VP9（8/10-bit）/ AV1（8/10-bit）**，并完成 4 项关键补齐——第三方 App Sandbox 自动代理、同步防死锁注册、`hev1+PQ` HDR10 兼容（精确拒绝假杜比视界 `dvcC`）以及 QuickTime XPC 全 4K + 10-bit `l10r`。
- **AMD CPPC 性能档防锁频修复**：
  - `PhxBringup 1.0.83` 内置 `gPhxCppcForceWrite` 强制重刷配合 `gpu-driver/scripts/phxcppc.sh` 与 `gpu-driver/scripts/phxwake.sh` 的非零 EPP 跳变（`64 -> -1`），彻底解决 Zen 5 / Strix Point 冷开机及 S4 唤醒后首次直写 `EPP=0` 导致 SMU 停留在 `2.00 GHz` 的问题。
- **HDMI 2.0 真实双屏硬件加速与热插拔**：
  - 通过 `phxhdmi` 守护进程 + `StrixAMDFB` 扩展管线提供独立副屏硬件加速输出，支持 **4K@60 / 2K@120 / 1080p 高刷** 热插拔与在线模式切换。
  - 采用 512B 通用 EDID 枚举 ABI（`phx_hdmi_state` v2）与可配置端口描述表（`/etc/strixarc/hdmi.conf` / `PHX_HDMI_PORT`），适配不同主板 HDMI 物理槽位。
- **S4 休眠唤醒闭环**：
  - 搭配 `SSDT-S3-FAKE` + `PhxSleepPolicy` + `phxwake_fast` 守护进程，在仅支持 Modern Standby (S0ix) 的 Strix Point 笔记本上实现稳定 S4 休眠与全链路唤醒恢复（GPU 唤醒重建实测约 **0.8–1.1s**）。
- **原生音频方案**：
  - 提供合规本地自建指南 [kexts-custom/SimpleHDA-guide/README_CN.md](kexts-custom/SimpleHDA-guide/README_CN.md)（零 Apple 闭源二进制分发）。
  - 参考机型（Realtek ALC256 `1D05:E004`）提供 `AppleALC` 源码补丁 [kexts-custom/AppleALC-1D05E004/README_CN.md](kexts-custom/AppleALC-1D05E004/README_CN.md)，实测四扬声器 7 级 DSP EQ 与内置阵列 DMIC 原生收音闭环（1000Hz 环回实测 **54.16 dB SNR**）。
- **Intel AX210 Wi-Fi 6E、蓝牙与 AirDrop（已实测可用）**：
  - 基于 `ForbiddenItlwm`（r149 补丁）与 `IntelBluetoothFirmware`（r128 S4 唤醒修复补丁）+ `ItlXhciKick`（消除 AMD xHCI USB HID 延迟），实现 macOS 26 原生 Wi-Fi 6E、S4 稳定蓝牙与双向 AirDrop（在正常 5GHz 路由器环境下已通过真机隔空投送实测可用；建议路由器使用 5GHz 信道 `149@80MHz`、避开局域网其他 Apple 设备通用控制单 BA 槽抢占；纯无线 Instant Hotspot 未实现）。

## 功能支持与已知边界矩阵

以下状态基于参考机型（MECHREVO 星耀 H 365 / Ryzen AI 9 H 365 / Radeon 880M / Intel AX210 / Realtek ALC256 `1D05:E004`）与通用 Strix Point 平台实测整理：

| 功能模块 | 状态 | 实测说明与边界条件 |
|---|---|---|
| Radeon 880M / 890M Metal 4 硬件加速 | 已支持 | `PhxBringup 1.0.83` + RADV 去 `BO_HANDLES` 补丁；120Hz 桌面 `bench141 dock` 114.0–117.2 fps（97.4–98.6% 1 拍率），动态 UMA 显存与自动 EDID 适配 |
| r156 WB GTT Fence / VBL 门控 / VCN 空闲 BAR0 清零 | 已支持 | 3s `dtrace` 内核栈 `queueFence=0` / 整颗 kext 非空闲采样 `0`；非 Strix 自动回退相位估算 |
| 三模式四档自适应 CPU/GPU DVFS | 已支持 | Tier 0–3 自动切换与 `<= 1.0s` 回落；平衡静置 `8.89 W` / `46–49°C`；非 TongFang 默认安全均衡档 |
| VCN 4.0.5 硬件编码（H.264 / HEVC / AV1） | 已支持 | H.264 4K、HEVC 8/10-bit 8K、AV1 8/10-bit 8K；VideoToolbox / FFmpeg / VideoProc 29/29 零注入实测通过 |
| VCN 4.0.5 硬件解码（H.264 / HEVC / VP9 / AV1） | 已支持 | 含 8/10-bit、HDR10（含 `hev1+PQ`）、第三方 App Sandbox、同步注册与 QuickTime XPC 全 4K + 10-bit `l10r` |
| AMD CPPC 性能档防锁频（`gPhxCppcForceWrite` + `64 -> -1`） | 已支持 | 冷开机与 S4 唤醒后强制重刷并执行非零 EPP 跳变，消除 SMU 性能档锁 `2.00 GHz` 问题 |
| 外接 HDMI 2.0 硬件加速双屏 | 已支持 | 4K@60 / 2K@120 / 1080p 高刷热插拔，512B EDID + 可配置端口槽位 |
| 内屏亮度调节（系统滑块 / 热键） | 已支持 | 支持 OLED / VESA AUX / PWM 自动探测；EC Query 原生 Fn+F1/F2 见下方限制 |
| S4 休眠与唤醒恢复 | 已支持 | `pmset -a hibernatemode 25` + `PhxSleepPolicy` + `phxwake_fast`（~0.8–1.1s GPU 重建） |
| 内置扬声器与内置麦克风 | 已支持（需按指南自建） | 参考机型四扬声器 7 级 DSP EQ + 内置 DMIC 54.16 dB SNR；其他声卡需匹配 `alcid` |
| Intel AX210 Wi-Fi 6E & 蓝牙 | 已支持 | 原生 Wi-Fi 6E 与 S4 蓝牙唤醒恢复（依赖 `ForbiddenItlwm` + `IntelBluetoothFirmware` + `ItlXhciKick`） |
| AirDrop（AWDL 双向隔空投送） | 已实测可用 | 在正常 5GHz 路由器环境下已通过真机隔空投送实测可用（依赖 `ForbiddenItlwm` + `BTLEAdvFixup`）；推荐路由器使用 5GHz 信道 `149@80MHz`、避开局域网其他 Apple 设备通用控制单 BA 槽抢占 |
| 3.5mm 耳机孔 / 组合麦 | 暂未实测 | 节点路径（`0x21`/`0x19`）已在参考 `AppleALC` 布局中配置就绪，因暂无 3.5mm 耳机尚未进行物理插拔实测 |
| HDMI 音频（3D） | 未实现 | 当前 HDMI 管线仅输出视频信号，不含 HDMI 数字音频流 |
| HDMI 2.1 FRL（>18 Gbps） | 未实现 | 当前仅支持 HDMI 2.0 TMDS（最高 600 MHz 像素时钟，如 4K@60 / 2K@120） |
| USB-C DP Alt Mode / USB4 视频输出 | 未实现 | 仅支持主板直连 HDMI 端口；USB-C 数据与充电正常 |
| 指纹识别模块 | 未实现 | 无 macOS 驱动支持 |
| 纯无线 Instant Hotspot | 未实现 | 受限于非原生 Apple Wi-Fi 芯片与 AWDL 协议边界 |
| Dolby Vision Profile 5 | 未实现 | 仅支持标准 SDR 与 HDR10（PQ / BT.2020）硬解与显示 |
| 键盘 EC Query Fn+F1 / Fn+F2 | 未实现（机型受限） | 仅特定 Insyde/TongFang 主板可通过定制 ACPI 映射，多数 OEM 需使用软件快捷键 |

### 安全与系统完整性提示（SIP / AMFI）

- 第三方未签名驱动与用户态 GPU/VCN 插件在 macOS 26 上需要加载 `AMFIPass.kext` 并在 `boot-args` 中配置 `-amfipassbeta` 与 `ipc_control_port_options=0`，同时按 OpenCore 常规流程关闭相关 SIP 位（`csr-active-config`）以便加载自编译 kext。
- **`phxdebug=1` 为必需参数，切勿删除**：`phxdebug=1` 绝非普通日志开关，而是用户态 GPU 固件加载器（`phxwake_fast` / `bringup5.sh` / `mesboot` / `phxhdmi` / `phxgcg`）调用 `PhxBringup` 特权接口（selector 100–116）的必需参数；删除后会导致用户态固件启动与硬件加速失效。
- **不建议**在日常环境全局开启 `amfi_get_out_of_my_way=1` 或完全禁用 AMFI（会破坏系统权限校验与 TCC 隐私弹窗）；请优先使用通用模板默认基线 `acpi=0x01040000 -amfipassbeta ipc_control_port_options=0 phxdebug=1`。
- 仓库中所有 `config.plist` 的 `SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 均为占位符，**严禁**直接使用占位符登录 Apple ID，请先使用 GenSMBIOS 生成唯一三码。

## 仓库目录结构

```text
MECHREVO-XingYao14-H365-macOS26-EFI/
├── README.md                          # 英文主文档：项目总览、实测能力与已知边界矩阵
├── README_CN.md                       # 简体中文镜像文档（本页）
├── PORTING_GUIDE.md                   # 英文版跨品牌 Strix Point 完整迁移手册
├── PORTING_GUIDE_CN.md                # 简体中文版跨品牌 Strix Point 完整迁移手册
├── LICENSE                            # 分模块多许可总声明与 MIT 全文
├── THIRD_PARTY_NOTICES.md             # 全部上游项目许可与强制版权声明
├── .gitignore                         # 构建产物、固件与临时文件忽略规则
├── tools/
│   └── audit_release.py               # 发布前 6 项红线自动体检脚本
├── efi/
│   ├── README.md / README_CN.md       # 双层 EFI 架构与隐私脱敏说明（中英双语）
│   ├── generic-strix-point/           # [Layer 1] 跨品牌通用 Strix Point OpenCore 模板
│   │   ├── README.md / README_CN.md
│   │   ├── EFI/OC/
│   │   │   ├── config.plist           # 去主板硬编码通用配置模板
│   │   │   └── ACPI/                  # 通用 SSDT（含 .aml 与可读 .dsl 源码）
│   │   └── scripts/
│   │       ├── set-cpu-cores.py       # 8 / 10 / 12 / 16 核补丁自动改写脚本
│   │       └── fetch-thirdparty-kexts.sh
│   └── board-mechrevo-xingyao-h365/   # [Layer 3] 参考机型完整脱敏配置与 ACPI
│       ├── README.md / README_CN.md
│       ├── config.plist
│       └── ACPI/                      # 5 份板级 SSDT（含 .aml 与 .dsl）
├── gpu-driver/
│   ├── common/include/                # 共享硬件寄存器定义（RDNA 3.5 / VCN 4.0.5）
│   ├── kernel/
│   │   ├── PhxBringup/                # PCI / PSP / SMU / VRAM / HDMI / GVA / r156 WB Fence & DVFS 核心驱动 (1.0.83)
│   │   ├── StrixAMDFB/                # 主副屏 IOFramebuffer、背光与 HDR 管线 (1.9.0)
│   │   └── PhxAccel/                  # IOAccelerator 桥接驱动（PolyForm Noncommercial 1.0.0）
│   ├── userspace/
│   │   ├── NVMTLDriver/               # Metal 4 用户态插件（PolyForm Noncommercial 1.0.0）
│   │   ├── mesa-patches/              # Mesa/RADV Strix Point (GFX1150) Darwin 补丁集（支持 -Dvideo-codecs=all）
│   │   ├── mesboot/                   # PSP / MES / RLC / VCN 4.0.5 固件启动与队列初始化
│   │   ├── phxhdmi/                   # HDMI 2.0 链路训练、512B EDID 与热插拔守护进程
│   │   ├── phxwake_fast/              # S4 唤醒快速重建（~0.8-1.1s）与守护进程
│   │   ├── StrixVCNDecoder/           # VideoToolbox VCN 4.0.5 硬件解码器插件
│   │   ├── StrixVCNEncoder/           # VideoToolbox VCN 4.0.5 硬件编码器插件（H.264/HEVC/AV1）
│   │   ├── libvcnvt/                  # VCN 4.0.5 用户态编解码注册库（含同步注册与沙盒自动代理）
│   │   ├── vcn_settle/                # VCN 解码器状态稳定辅助工具
│   │   ├── icon_warmup/               # 桌面图标渲染预热工具
│   │   └── regdump96/                 # GPU 寄存器只读诊断转储工具
│   ├── scripts/                       # 固件拉取、全量构建、启动/唤醒脚本与 Display Override 生成器
│   └── launchd/                       # 开机初始化、唤醒、HDMI 与电源管理 LaunchDaemons 模板
└── kexts-custom/
    ├── README.md / README_CN.md       # 定制与补丁 kext 总表（中英双语）
    ├── ItlXhciKick/                   # AMD xHCI 1ms 事件轮询驱动（MIT）
    ├── PhxSleepPolicy/                # 强制 S4 休眠策略驱动（MIT）
    ├── AppleALC-1D05E004/             # ALC256 (1D05:E004) 布局 21 与内置麦补丁（BSD-3-Clause）
    ├── ForbiddenItlwm-r149/           # Intel Wi-Fi 6E + AWDL/AirDrop 补丁（GPL-2.0）
    ├── IntelBluetoothFirmware-r128/   # Intel AX210 蓝牙 S4 恢复补丁（GPL-3.0）
    └── SimpleHDA-guide/               # 合规自建 SimpleHDA.kext 与 HAL 插件文档
```

## 快速开始

### 路径 A：其他品牌 Strix Point 笔记本 / 迷你主机（推荐）

请从通用模板 `efi/generic-strix-point/`（详见 [efi/generic-strix-point/README_CN.md](efi/generic-strix-point/README_CN.md)）出发，并完整阅读 [PORTING_GUIDE_CN.md](PORTING_GUIDE_CN.md)：

1. **按物理核数改写 CPU 补丁**（8 / 10 / 12 / 16 核）：
   ```bash
   python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12 --dry-run
   python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12
   ```
2. **生成唯一 SMBIOS 三码**（推荐机型 `MacBookPro16,1`）并用 SSDTTime 生成本机 `SSDT-PLUG-ALT.aml`。
3. **拉取官方 AMD 核显固件**（需在用户本机联网拉取，仓库不打包闭源 `.bin`）：
   ```bash
   bash gpu-driver/scripts/fetch-amdgpu-fw.sh
   ```
4. **构建驱动与用户态组件**：
   ```bash
   bash gpu-driver/scripts/build-all.sh
   zsh gpu-driver/kernel/PhxBringup/build.sh
   zsh gpu-driver/kernel/PhxAccel/build.sh
   make -C gpu-driver/kernel/StrixAMDFB
   ```
5. **拉取上游常规 kext 并按指南自建音频驱动**：
   ```bash
   bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list
   ```
   参考 [kexts-custom/SimpleHDA-guide/README_CN.md](kexts-custom/SimpleHDA-guide/README_CN.md) 本地构建 `SimpleHDA.kext`。

### 路径 B：参考机型 `MECHREVO 星耀 14 / Ryzen AI 9 H 365`

如果你的硬件与参考机型（Ryzen AI 9 H 365 10C/20T、Radeon 880M、Insyde BIOS、ALC256 `1D05:E004`、Intel AX210）完全一致：

**方式 B1：同机型免编译 EFI 下载（推荐，两步完成）**
1. 前往 [GitHub Releases (`v1.0-preview`)](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases/tag/v1.0-preview) 下载 `EFI-mechrevo-xingyao14-h365-v1.0-preview.zip`，校验 `SHA256SUMS.txt` 后将 `EFI/` 拷贝至 ESP，并用 GenSMBIOS（`MacBookPro16,1`）替换 `EFI/OC/config.plist` 中的 SMBIOS 占位符；
2. 引导进入 macOS 26 后，从 [Shrewdzl/strix-point-radeon-macos Releases (`v1.0-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) 运行 `sudo ./install.sh` 一键安装 Radeon 880M 核显驱动栈，并执行 `sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0` 开启 S4 休眠；如需内置四扬声器与阵列麦，可选按 [kexts-custom/SimpleHDA-guide/README_CN.md](kexts-custom/SimpleHDA-guide/README_CN.md) 本地自建 `SimpleHDA.kext` 并在 `config.plist` 中启用。

**方式 B2：全源码手动构建**
1. 直接以 [efi/board-mechrevo-xingyao-h365/config.plist](efi/board-mechrevo-xingyao-h365/config.plist) 及 `efi/board-mechrevo-xingyao-h365/ACPI/` 为起点，参考 [efi/board-mechrevo-xingyao-h365/README_CN.md](efi/board-mechrevo-xingyao-h365/README_CN.md) 替换个人 SMBIOS 三码；
2. 完成路径 A 中的步骤 3–5（固件拉取、核显驱动编译、上游 kext 拉取与 `SimpleHDA` 本地自建）；
3. 若需要内置四扬声器 + 阵列麦与 AX210 S4/AirDrop 增强，按 [kexts-custom/README_CN.md](kexts-custom/README_CN.md) 应用对应源码补丁并本地编译。

## 发布前红线体检

本仓库内置自动化校验脚本 [tools/audit_release.py](tools/audit_release.py)，可在提交或发布前一键执行 6 项体检（隐私扫描、禁发二进制扫描、plist/shell/python 语法校验、跨模块 HDMI ABI 一致性、许可证完备性、文档死链检查）：

```bash
/usr/bin/python3 -I -S tools/audit_release.py
```

## 致谢

本项目站在多个优秀开源项目肩膀上构建，向 NullMoth Systems、Asada8851/StrixArc、luuumi-dev/nullarc、Mesa/Cobalt64、Acidanthera、retropineaple/ForbiddenItlwm、lshbluesky/IntelBluetoothFirmware、laobamac/SimpleHDA、VoodooI2C 以及 AMD-OSX 社区致谢。完整上游清单与强制版权声明见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
