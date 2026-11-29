# Strix Point (Radeon 880M / 890M) 跨品牌迁移手册

[English](PORTING_GUIDE.md) | 简体中文

本手册面向**其他品牌同款 AMD Ryzen AI 300 / Strix Point（Radeon 880M / 890M，RDNA 3.5 GFX1150）笔记本与迷你主机（MiniPC）**，说明如何基于通用模板 `efi/generic-strix-point/` 与可移植核显驱动栈完成从零适配。

> 请**不要**直接照搬 `efi/board-mechrevo-xingyao-h365/` 中的 Insyde 主板专用 ACPI 补丁与 PCI 路径；务必从 [efi/generic-strix-point/EFI/OC/config.plist](efi/generic-strix-point/EFI/OC/config.plist) 起步。

---

## 1. CPU 物理核数与电源管理（`set-cpu-cores.py` & `SSDT-PLUG-ALT`）

AMD Vanilla 内核补丁 `Kernel -> Patch [00..03]`（`algrey - Force cpuid_cores_per_package`）必须与你机器的**物理核心数**严格一致，否则开机直接卡死或内核崩溃。

### 1.1 一键修改物理核数

使用 [efi/generic-strix-point/scripts/set-cpu-cores.py](efi/generic-strix-point/scripts/set-cpu-cores.py) 自动更新 `config.plist`：

| 典型处理器型号 | 物理核心数 | 十六进制字节 | 命令示例 |
|---|---:|---|---|
| Ryzen AI 7 / 8 核 Strix Point 型号 | 8 核 | `08` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 8` |
| Ryzen AI 9 365 / H 365 | 10 核 | `0A` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 10` |
| Ryzen AI 9 HX 370 / HX 375 | 12 核 | `0C` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12` |
| 16 核桌面 / 工作站 Zen 5 型号 | 16 核 | `10` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 16` |

建议先加 `--dry-run` 预览修改内容，也可通过 `--config` 指定自定义的 `config.plist` 路径：

```bash
python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12 --dry-run
python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12 --config path/to/EFI/OC/config.plist
```

### 1.2 为目标主板重新生成 `SSDT-PLUG-ALT.aml`

不同主板的 DSDT 处理器命名空间（如 `\_SB.PLTF.C000`、`\_SB.CPUS.C000` 或 `\_PR.P000`）并不相同，因此通用模板仅内置 `SSDT-EC-USBX-LAPTOP.aml` 与 `SSDT-S3-FAKE.aml`：

1. 在 Windows 或 Linux 下使用 [SSDTTime](https://github.com/corpnewt/SSDTTime) 导出本机 `DSDT.aml` 并执行 **PluginType (`SSDT-PLUG-ALT`)** 生成；
2. 将生成的 `SSDT-PLUG-ALT.aml` 放入 `EFI/OC/ACPI/` 并在 `config.plist` 的 `ACPI -> Add` 中启用；
3. 同步使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 为 `MacBookPro16,1` 生成唯一的 `SystemSerialNumber`、`MLB`、`SystemUUID` 与 `ROM`（填入 `PlatformInfo -> Generic`）。

---

## 2. BIOS 设置与 UMA 显存自适应

### 2.1 推荐 BIOS 选项

- **Secure Boot**：Disabled
- **Fast Boot**：Disabled
- **Above 4G Decoding / Re-Size BAR**：保持默认开启（若主板提供选项）
- **UMA Frame Buffer Size（显存大小）**：建议 `Auto` 或 `4 GiB`；若 OEM BIOS 锁定为较小显存也无需焦虑
- **UEFI MMIO 兼容性**：若在 `ExitBootServices` 阶段卡住（部分 Insyde / Lenovo BIOS 暴露超大连续 MMIO 区域），保持 `DevirtualiseMmio = true`、`SetupVirtualMap = false`，并参考 [efi/board-mechrevo-xingyao-h365/README_CN.md](efi/board-mechrevo-xingyao-h365/README_CN.md) 应用 OpenCore `lenovo-mmio-split` 补丁

### 2.2 动态 TMR 与按宿主 RAM 自动缩放显存池

可移植版驱动栈（`PhxBringup 1.0.83-portable` + `mesboot` + `PhxAccel r153-portable`）已去除固定 4 GiB UMA 硬编码：

- 支持 **`512 MiB / 1 GiB / 2 GiB / 4 GiB+`** 任意 BIOS UMA 显存配置，自动计算 PSP TMR（Trusted Memory Region）与安全保留区偏移；
- 根据宿主物理内存容量（16 GB / 24 GB / 32 GB / 64 GB+）自动缩放 GTT/VRAM 共享显存池上限，避免小内存机型 OOM 或大内存机型资源受限。

---

## 3. 屏幕与显示自动适配（`StrixAMDFB 1.9.0-portable`）

`StrixAMDFB 1.9.0-portable` 移除了对参考机型分辨率、色深、背光方式和面板类型的硬编码，开箱执行全自动探测：

1. **自动 eDP EDID 读取与分辨率识别**：启动时直接从 DCN 硬件链路与固件 GOP 读取本机 eDP EDID 与当前活动时序；
2. **自动刷新率保护（防超频）**：仅枚举 EDID 合法支持的刷新率并自动钳位垂直总行数，避免非 120Hz 面板被错误超频黑屏；
3. **安全默认 SDR / 8-bit + 自动 10-bit 探测**：默认以高兼容 SDR 8-bit 起步，若 EDID 声明原生 10-bit 色深且面板支持则自动启用 10-bit；
4. **OLED / VESA AUX / PWM 三档背光自动探测**：自动检测 eDP DPCD OLED 亮度寄存器、标准 VESA DPCD AUX 背光寄存器与传统 DCN PWM 调光通道，无需按面板手动改代码；
5. **MiniPC / 无内屏自动识别**：若检测到不存在内置 eDP 面板（例如 Strix Point 迷你主机），自动回退为纯外接显示模式，不强行构造虚假内屏。

### 3.1 显示与驱动覆盖 `boot-args` 速查表

> **必需参数提醒（切勿删除 `phxdebug=1`）**：模板默认 `boot-args` 中包含的 `phxdebug=1` **绝非普通日志开关**，而是用户态 GPU 固件加载器（`phxwake_fast` / `bringup5.sh` / `mesboot` / `phxhdmi` / `phxgcg`）调用 `PhxBringup` 特权接口（selector 100–116）的必需参数，任何情况下都不要将其移除，否则核显固件加载与硬件加速将失败。

如果目标屏幕 EDID 异常、颜色发灰、高刷闪烁或需要强制测试特定模式，可在 OpenCore `boot-args` 中追加以下覆盖参数：

| boot-arg 参数 | 作用说明 | 适用场景 |
|---|---|---|
| `phxdebug=1` | 开放 `PhxBringup` 特权接口（selector 100–116）给用户态 GPU 固件加载器（`phxwake_fast` / `bringup5.sh` / `mesboot` / `phxhdmi` / `phxgcg`） | **必需基线参数，绝非普通日志开关，切勿删除** |
| `-strix8bit` | 强制输出 8-bit 色深 | 10-bit 面板出现抖动、色带或花屏时排障 |
| `-strix10bit` | 强制启用 10-bit 色深 | EDID 未正确上报 10-bit 能力但硬件支持时 |
| `-strixsdr` | 强制锁定 SDR 模式，关闭 HDR 链路 | OLED/IPS 面板开启 HDR 后发灰、过曝或泛白 |
| `strixhdr=4` | 显式指定 HDR 管线模式（`4` 为 PQ/HDR10 管线） | 在支持 HDR10 的内屏上显式启用 HDR 管线 |
| `-strixvtotal` / `strixvtotal=<N>` | 强制覆盖内屏 VTotal 时序参数 | 部分面板高刷切换需要微调消隐行数时使用 |
| `-strix60` | 锁定较低刷新率（60Hz） | 高刷 eDP 链路不稳定时快速兜底 |
| `-strixbuiltin` | 强制将主显示识别为内置面板 | 笔记本内屏被误判为外接屏时 |
| `-strixextonly` | 强制纯外接显示模式 | MiniPC 或拆屏主板排障 |
| `-strixnoext` | 禁用 `StrixAMDFB` 与 `PhxBringup` 扩展 HDMI 副屏管线 | 外接 HDMI 异常导致进桌面卡死时隔离排障 |
| `-strixnoscaled` | 禁用内置 HiDPI 缩放模式表 | 仅需原生像素分辨率调试时 |
| `-strixswcursor` | 强制软件光标 | 硬件光标残影或撕裂排障 |
| `-strixfboff` | 禁用 `StrixAMDFB.kext` 接管 | 画面黑屏时的应急救援开关（回退 GOP/VESA） |
| `-phxfboff` | 同时禁用 `StrixAMDFB` 与 `PhxAMDFB` 帧缓冲 | 深度排查图形内核崩溃时的最小启动开关 |
| `-phxbringupoff` | 禁用 `PhxBringup.kext` 硬件接管 | 核显初始化卡死时安全进入纯软件渲染桌面 |

### 3.2 使用 `generate-display-override.py` 生成 HiDPI / EDID 覆盖文件

如需为非标准分辨率内屏生成 macOS Display Override plist（自定义 HiDPI 缩放比例、自定义分辨率或亮度元数据），运行 [gpu-driver/scripts/generate-display-override.py](gpu-driver/scripts/generate-display-override.py)：

```bash
python3 gpu-driver/scripts/generate-display-override.py \
  --width 2560 --height 1600 \
  --name "AMD Radeon Internal Display" \
  --output /tmp/DisplayProductID-717
```

也可直接传入 `--edid path/to/panel.edid`、`--scales 1.0,1.25,1.5,2.0`、`--peak-nits 500 --sdr-nits 250`，再按 macOS 规范复制到 `/Library/Displays/Contents/Resources/Overrides/DisplayVendorID-756e6b6e/`。

---

## 4. 外接 HDMI 端口槽位适配（`/etc/strixarc/hdmi.conf` & `PHX_HDMI_PORT`）

不同 Strix Point 主板将物理 HDMI 接口布线到不同的 AMD DCN DIG / PHY / DDC / HPD 通道。`phxhdmi`（位于 `gpu-driver/userspace/phxhdmi/`）默认使用 `dig1`（对应 `uniphy_b` / `ddc2` / `hpd2` / `hpd_gpio_bit=8`），支持免重编译动态适配其他主板：

### 4.1 方式一：环境变量快速探测（推荐先测）

支持预设档位 `dig0` / `dig1` / `dig2` / `dig3`（别名 `uniphy_a..d` / `ddc1..4` / `hpd1..4`）：

```bash
sudo PHX_HDMI_PORT=dig0 /Users/Shared/gpu/phxhdmi status
sudo PHX_HDMI_PORT=dig2 /Users/Shared/gpu/phxhdmi status
```

### 4.2 方式二：写入持久配置文件 `/etc/strixarc/hdmi.conf`

确认对应端口能读到 HPD 与 EDID 后，创建 `/etc/strixarc/hdmi.conf`（亦可通过环境变量 `PHX_HDMI_CONF` 指向其他路径）：

```ini
# 方式 A：直接使用内置预设档位（dig0 / dig1 / dig2 / dig3）
port = dig2

# 方式 B：或精细覆盖单个硬件寄存器索引（按需取消注释）
# dig_idx = 2
# phy_id = 2
# pll_id = 22
# ddc_idx = 3
# hpd_idx = 3
# hpd_gpio_bit = 16
# crtc_idx = 1
```

`org.strixarc.phxhdmid`（模板位于 [gpu-driver/launchd/org.strixarc.phxhdmid.plist](gpu-driver/launchd/org.strixarc.phxhdmid.plist)）启动时会自动加载 `/etc/strixarc/hdmi.conf`。

---

## 5. 固件获取与完整构建顺序

所有源码均可在 macOS 上安装 Xcode Command Line Tools 后直接本地编译，严格按以下顺序执行：

### 步骤 1：联网拉取官方 AMD GPU 固件并校验 SHA-256

```bash
bash gpu-driver/scripts/fetch-amdgpu-fw.sh
```

默认输出至 `/Users/Shared/gpu/fw`（可通过 `STRIXARC_HOME` 或位置参数修改），脚本自动校验全部 Strix Point（GC 11.5.0 / PSP 14.0.1 / DCN 3.5 / VCN 4.0.5 / SDMA 6.1.0 / MES 11.5.0）固件哈希。

### 步骤 2：编译全部用户态工具、VCN 解码器与 Metal 插件

```bash
bash gpu-driver/scripts/build-all.sh
```

该脚本依次构建 `libvcnvt`、`mesboot`、`phxwake_fast`（含 `phxwaked`）、`phxhdmi`、`vcn_settle`、`icon_warmup`、`regdump96`、`StrixVCNDecoder`、`StrixVCNEncoder` 以及 `NVMTLDriver`（如需跳过某项，支持 `--skip-vcn` / `--skip-nvmtl`）。如需自编译 Mesa/RADV Darwin 后端，请按 [gpu-driver/userspace/mesa-patches/README.txt](gpu-driver/userspace/mesa-patches/README.txt) 应用 12 份补丁、开启 `-Dvideo-codecs=all`（启用 H.264/HEVC/AV1 硬件编码）并合入 r156 Darwin `BO_HANDLES` 跳过优化。

### 步骤 3：编译三大核心核显驱动 kext

```bash
zsh gpu-driver/kernel/PhxBringup/build.sh
zsh gpu-driver/kernel/PhxAccel/build.sh
make -C gpu-driver/kernel/StrixAMDFB
```

同时按需编译通用自研辅助 kext（`ItlXhciKick` 与 `PhxSleepPolicy`）：

```bash
bash kexts-custom/ItlXhciKick/build.sh
bash kexts-custom/PhxSleepPolicy/build.sh
```

### 步骤 4：拉取上游标准 OpenCore Kexts

```bash
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --fetch /tmp/strix-kexts
```

### 步骤 5：合规本地自建音频驱动 `SimpleHDA`

参照 [kexts-custom/SimpleHDA-guide/README_CN.md](kexts-custom/SimpleHDA-guide/README_CN.md)，使用你自己合法获取的 Apple KDK 构建 `SimpleHDA.kext` 并部署 `AppleHDAHALPlugIn.bundle`。

### 步骤 6：部署 LaunchDaemons 与 S4 休眠策略

将 `gpu-driver/scripts/` 中的运行时脚本（`phxboot.sh`、`bringup5.sh`、`phxwake.sh`、`phxcppc.sh`、`phxgcg.sh`）与编译产物部署至 `/Users/Shared/gpu/`，按需安装 `gpu-driver/launchd/` 中的 LaunchDaemon plist，并启用 S4 休眠：

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```

---

## 6. 声卡、网卡、EC 与排错救援指南

### 6.1 声卡（`alcid` 与 `DeviceProperties`）

- 先在 Windows/Linux 查明本机 HDA Codec 型号（如 ALC256 / ALC257 / ALC295 / ALC287）与子系统 ID（`Subsystem ID`）；
- 在 `boot-args` 中设置 `alcid=XX`（或在 `DeviceProperties -> Add` 对应 HDA PCI 路径下写入 `layout-id`）；
- 仅当你的机器与参考机型同为 Realtek ALC256 `1D05:E004` 时，才需要应用 [kexts-custom/AppleALC-1D05E004/README_CN.md](kexts-custom/AppleALC-1D05E004/README_CN.md) 中的补丁；其他机型直接使用上游 `AppleALC.kext`。

### 6.2 无线网卡与蓝牙（Intel vs MediaTek / Qualcomm）

- **Intel AX210 / AX200（推荐）**：完全支持。可按 [kexts-custom/ForbiddenItlwm-r149/README_CN.md](kexts-custom/ForbiddenItlwm-r149/README_CN.md) 与 [kexts-custom/IntelBluetoothFirmware-r128/README_CN.md](kexts-custom/IntelBluetoothFirmware-r128/README_CN.md) 构建原生 Wi-Fi 6E、已实测可用的 AWDL/AirDrop 与 S4 蓝牙恢复驱动，并在 `DeviceProperties` 中为网卡 PCI 路径添加 `built-in = <01>`。AirDrop 在正常 5GHz 路由器环境下已通过真机隔空投送实测可用，推荐路由器使用 5GHz 信道 `149@80MHz` 并避开局域网其他 Apple 设备通用控制单 BA 槽抢占（纯无线 Instant Hotspot 仍受限于非原生 Wi-Fi 芯片与 AWDL 协议边界而未实现）。
- **MediaTek MT7922 / MT7925 或 Qualcomm QCNCM865**：目前 macOS 26 无成熟开源驱动。若主板为 M.2 2230 可拆卸网卡槽，建议更换为 Intel AX210；若网卡焊死，则使用 USB 以太网/Wi-Fi 方案，并从 `config.plist` 中禁用 Intel Wi-Fi/BT 相关 kext。

### 6.3 嵌入式控制器（为什么默认关闭 `-phxtongfangec`）

- `PhxBringup 1.0.83-portable` 默认**关闭** TongFang/MECHREVO 专用 EC MMIO 访问逻辑（`gEramPtr == nullptr`，`ec_thm = -1`），避免在其他品牌（ASUS / Lenovo / HP / Minisforum / Beelink 等）主板上误读写未知 EC 寄存器导致风扇异常、键盘失灵或硬断电；
- 未加 `-phxtongfangec` 时，r156 全部通用优化（WB GTT Fence `debug.phx_wb_fence=1`、VBL 门控 `debug.phx_vbl_gate_us=4500` 含非 Strix `lastScanoutPipe0Abs` 相位回退、VCN 空闲 BAR0 清零 `debug.phxvcn_bar0_skips` 以及三模式四档自适应 DVFS `debug.phx_dvfs_auto=1`）均正常工作，自适应 DVFS 默认安全映射到均衡档（`ecMode=1`：Tier 0 `600 MHz / EPP 128`、Tier 1 `1600 MHz / EPP 64`、Tier 2 `2000 MHz / EPP 64`、Tier 3 `1800–2400 MHz / EPP 64`），也可通过 `debug.phxcpu_mode`（`2` 静音 / `3` 性能）切换档位；
- 仅在确认主板采用兼容 TongFang EC 寄存器映射时，才显式在 `boot-args` 中加入 `-phxtongfangec`。

### 6.4 排错与应急救援开关

如果新机器首次移植出现卡跑码、黑屏、外屏异常或唤醒失败，建议按“最小化 → 逐层开启”原则排查：

1. **进不了系统 / 核显加载阶段崩溃**：
   - 临时追加 `-v keepsyms=1 -phxbringupoff -phxfboff`，先验证 CPU 核数补丁、ACPI 与基础引导能否稳定进入软件渲染桌面；
2. **内核能进但内屏黑屏 / 花屏 / 闪屏**：
   - 保留 `PhxBringup`，临时追加 `-strixfboff` 验证是否帧缓冲导致；
   - 若进入后色彩或刷新率异常，依次尝试 `-strixsdr -strix8bit -strix60`；
3. **插 HDMI 卡顿或外屏无信号**：
   - 追加 `-strixnoext` 隔离外屏管线；
   - 进桌面后使用 `PHX_HDMI_PORT=dig0..dig3` 轮询探测正确物理槽位并写入 `/etc/strixarc/hdmi.conf`；
4. **保留一份可启动的救援 U 盘 EFI**：
   - 每次改动 `config.plist` 或新编 kext 前，先在 U 盘验证可引导后再同步到内置 EFI 分区。
