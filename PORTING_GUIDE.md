# Cross-Brand Porting Guide for Strix Point (Radeon 880M / 890M)

English | [简体中文](PORTING_GUIDE_CN.md)

This guide is written for **other brands of AMD Ryzen AI 300 / Strix Point (Radeon 880M / 890M, RDNA 3.5 GFX1150) laptops and MiniPCs**, walking through a clean bring-up starting from the generic template `efi/generic-strix-point/` and the portable iGPU driver stack.

> **Do not** blindly copy Insyde board-specific ACPI patches or PCI device paths from `efi/board-mechrevo-xingyao-h365/`; always start from [efi/generic-strix-point/EFI/OC/config.plist](efi/generic-strix-point/EFI/OC/config.plist).

---

## 1. CPU Physical Core Count & Power Management (`set-cpu-cores.py` & `SSDT-PLUG-ALT`)

The AMD Vanilla kernel patches `Kernel -> Patch [00..03]` (`algrey - Force cpuid_cores_per_package`) must strictly match your processor's **physical core count**, or macOS will hang or kernel panic during boot.

### 1.1 Patch Physical Core Count Automatically

Use [efi/generic-strix-point/scripts/set-cpu-cores.py](efi/generic-strix-point/scripts/set-cpu-cores.py) to update `config.plist`:

| Typical Processor Model | Physical Cores | Hex Byte | Example Command |
|---|---:|---|---|
| Ryzen AI 7 / 8-core Strix Point models | 8 cores | `08` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 8` |
| Ryzen AI 9 365 / H 365 | 10 cores | `0A` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 10` |
| Ryzen AI 9 HX 370 / HX 375 | 12 cores | `0C` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12` |
| 16-core desktop / workstation Zen 5 models | 16 cores | `10` | `python3 efi/generic-strix-point/scripts/set-cpu-cores.py 16` |

Preview the diff with `--dry-run` first, or pass `--config` to target a custom `config.plist` path:

```bash
python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12 --dry-run
python3 efi/generic-strix-point/scripts/set-cpu-cores.py 12 --config path/to/EFI/OC/config.plist
```

### 1.2 Generate a Board-Specific `SSDT-PLUG-ALT.aml`

Different motherboards declare different DSDT processor namespaces (such as `\_SB.PLTF.C000`, `\_SB.CPUS.C000`, or `\_PR.P000`), so the generic template only bundles `SSDT-EC-USBX-LAPTOP.aml` and `SSDT-S3-FAKE.aml`:

1. Dump your board's `DSDT.aml` under Windows or Linux and generate **PluginType (`SSDT-PLUG-ALT`)** using [SSDTTime](https://github.com/corpnewt/SSDTTime);
2. Copy the generated `SSDT-PLUG-ALT.aml` into `EFI/OC/ACPI/` and enable it under `ACPI -> Add` in `config.plist`;
3. Generate unique `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` values for `MacBookPro16,1` with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and fill them into `PlatformInfo -> Generic`.

---

## 2. BIOS Settings & Dynamic UMA Memory Adaptation

### 2.1 Recommended BIOS Settings

- **Secure Boot**: Disabled
- **Fast Boot**: Disabled
- **Above 4G Decoding / Re-Size BAR**: Keep enabled by default (if exposed by the BIOS)
- **UMA Frame Buffer Size**: `Auto` or `4 GiB` recommended (if locked to a smaller value by an OEM BIOS, the portable driver handles it automatically)
- **UEFI MMIO Compatibility**: If boot hangs at `ExitBootServices` (common on Insyde / Lenovo firmware exposing oversized contiguous MMIO regions), keep `DevirtualiseMmio = true` and `SetupVirtualMap = false`, and apply the OpenCore `lenovo-mmio-split` patch as documented in [efi/board-mechrevo-xingyao-h365/README.md](efi/board-mechrevo-xingyao-h365/README.md)

### 2.2 Dynamic TMR & Host-RAM-Proportional Memory Pool Scaling

The portable driver stack (`PhxBringup 1.0.83-portable` + `mesboot` + `PhxAccel r153-portable`) removes fixed 4 GiB UMA assumptions:

- Supports **`512 MiB / 1 GiB / 2 GiB / 4 GiB+`** BIOS UMA configurations, automatically computing PSP TMR (Trusted Memory Region) and safe reserved-region offsets;
- Automatically scales the shared GTT/VRAM pool cap according to total host physical RAM (16 GB / 24 GB / 32 GB / 64 GB+), preventing OOM on smaller-RAM systems without starving larger-RAM machines.

---

## 3. Automatic Display & Panel Adaptation (`StrixAMDFB 1.9.0-portable`)

`StrixAMDFB 1.9.0-portable` removes all hardcoded assumptions about the reference laptop's resolution, color depth, backlight method, and panel type, performing automatic detection out of the box:

1. **Automatic eDP EDID & Timing Detection**: Reads the panel's native eDP EDID and active timings directly from the DCN hardware link and firmware GOP at boot;
2. **Refresh-Rate Bounds Protection (Anti-Overclock)**: Enumerates only EDID-supported refresh rates and clamps vertical total lines automatically so non-120Hz panels are never overclocked into a black screen;
3. **Safe SDR / 8-bit Default + Automatic 10-bit Probing**: Starts safely in SDR 8-bit for maximum compatibility and automatically enables native 10-bit when advertised and supported by the panel EDID;
4. **3-Tier Automatic Backlight Probing (OLED / VESA AUX / PWM)**: Automatically probes eDP DPCD OLED luminance registers, standard VESA DPCD AUX backlight registers, and legacy DCN PWM channels without per-panel code changes;
5. **Automatic MiniPC / Headless Detection**: If no internal eDP panel is detected (such as on a Strix Point MiniPC), automatically switches to external-display-only mode instead of fabricating a phantom internal panel.

### 3.1 Display & Driver Override `boot-args` Reference

> **Mandatory Flag Reminder (Do NOT remove `phxdebug=1`)**: The `phxdebug=1` flag in the template's baseline `boot-args` is **not** an ordinary verbose logging switch—it is required by userspace GPU firmware/bring-up loaders (`phxwake_fast`, `bringup5.sh`, `mesboot`, `phxhdmi`, `phxgcg`) to invoke privileged `PhxBringup` user-client interfaces (selectors 100–116). Never remove it, or GPU firmware initialization and hardware acceleration will fail.

If your panel has a quirky EDID, washed-out colors, high-refresh flicker, or needs targeted testing, append any of the following override flags to OpenCore `boot-args`:

| boot-arg Flag | Effect | When to Use |
|---|---|---|
| `phxdebug=1` | Exposes privileged `PhxBringup` interfaces (selectors 100–116) to userspace GPU firmware loaders (`phxwake_fast`, `bringup5.sh`, `mesboot`, `phxhdmi`, `phxgcg`) | **Mandatory baseline flag — not a debug log toggle; do NOT remove** |
| `-strix8bit` | Forces 8-bit color depth output | Troubleshooting dithering, banding, or corruption on 10-bit panels |
| `-strix10bit` | Forces 10-bit color depth | When a panel supports 10-bit hardware output but omits it in EDID |
| `-strixsdr` | Locks SDR mode and disables the HDR pipeline | When OLED/IPS panels look washed out or overexposed with HDR enabled |
| `strixhdr=4` | Explicitly selects HDR pipeline mode (`4` = PQ/HDR10 pipeline) | Explicitly enabling HDR10 on a capable internal panel |
| `-strixvtotal` / `strixvtotal=<N>` | Overrides internal panel VTotal timing lines | Fine-tuning blanking lines for sensitive high-refresh panels |
| `-strix60` | Locks refresh rate to 60Hz | Quick fallback if high-refresh eDP links are unstable |
| `-strixbuiltin` | Forces primary display to be flagged as built-in | When a laptop internal screen is misdetected as external |
| `-strixextonly` | Forces external-display-only mode | MiniPCs or headless/lid-removed board troubleshooting |
| `-strixnoext` | Disables extended HDMI secondary display pipeline in `StrixAMDFB` and `PhxBringup` | Isolating desktop hangs caused by an external HDMI connection |
| `-strixnoscaled` | Disables built-in HiDPI scaled mode table | Debugging native pixel resolution only |
| `-strixswcursor` | Forces software cursor rendering | Troubleshooting hardware cursor ghosting or tearing |
| `-strixfboff` | Disables `StrixAMDFB.kext` takeover | Emergency black-screen fallback (reverts to GOP/VESA) |
| `-phxfboff` | Disables both `StrixAMDFB` and `PhxAMDFB` framebuffers | Minimal boot toggle when isolating framebuffer kernel panics |
| `-phxbringupoff` | Disables `PhxBringup.kext` hardware takeover | Safe fallback to pure software-rendered desktop if GPU init hangs |

### 3.2 Generating HiDPI / EDID Overrides with `generate-display-override.py`

To generate a macOS Display Override plist for non-standard internal panels (custom HiDPI scale factors, resolutions, or luminance metadata), run [gpu-driver/scripts/generate-display-override.py](gpu-driver/scripts/generate-display-override.py):

```bash
python3 gpu-driver/scripts/generate-display-override.py \
  --width 2560 --height 1600 \
  --name "AMD Radeon Internal Display" \
  --output /tmp/DisplayProductID-717
```

You can also pass `--edid path/to/panel.edid`, `--scales 1.0,1.25,1.5,2.0`, and `--peak-nits 500 --sdr-nits 250`, then copy the output to `/Library/Displays/Contents/Resources/Overrides/DisplayVendorID-756e6b6e/`.

---

## 4. External HDMI Port Routing (`/etc/strixarc/hdmi.conf` & `PHX_HDMI_PORT`)

Different Strix Point motherboards wire the physical HDMI connector to different AMD DCN DIG / PHY / DDC / HPD lanes. `phxhdmi` (under `gpu-driver/userspace/phxhdmi/`) defaults to `dig1` (`uniphy_b` / `ddc2` / `hpd2` / `hpd_gpio_bit=8`) and adapts dynamically without recompilation:

### 4.1 Method 1: Quick Probing via Environment Variable (Recommended First)

Supported preset profiles: `dig0` / `dig1` / `dig2` / `dig3` (aliases `uniphy_a..d` / `ddc1..4` / `hpd1..4`):

```bash
sudo PHX_HDMI_PORT=dig0 /Users/Shared/gpu/phxhdmi status
sudo PHX_HDMI_PORT=dig2 /Users/Shared/gpu/phxhdmi status
```

### 4.2 Method 2: Persistent Configuration in `/etc/strixarc/hdmi.conf`

Once you identify the port that reports HPD and reads EDID, create `/etc/strixarc/hdmi.conf` (or point `PHX_HDMI_CONF` to an alternate path):

```ini
# Option A: Use a built-in preset profile (dig0 / dig1 / dig2 / dig3)
port = dig2

# Option B: Fine-grained hardware lane overrides (uncomment as needed)
# dig_idx = 2
# phy_id = 2
# pll_id = 22
# ddc_idx = 3
# hpd_idx = 3
# hpd_gpio_bit = 16
# crtc_idx = 1
```

`org.strixarc.phxhdmid` (template at [gpu-driver/launchd/org.strixarc.phxhdmid.plist](gpu-driver/launchd/org.strixarc.phxhdmid.plist)) automatically loads `/etc/strixarc/hdmi.conf` on startup.

---

## 5. Firmware Fetching & Full Build Order

All source components compile directly on macOS with Xcode Command Line Tools installed. Follow this exact order:

### Step 1: Fetch Official AMD GPU Firmware & Verify SHA-256

```bash
bash gpu-driver/scripts/fetch-amdgpu-fw.sh
```

Outputs to `/Users/Shared/gpu/fw` by default (override via `STRIXARC_HOME` or a positional argument) and verifies SHA-256 hashes for all Strix Point firmware blobs (GC 11.5.0 / PSP 14.0.1 / DCN 3.5 / VCN 4.0.5 / SDMA 6.1.0 / MES 11.5.0).

### Step 2: Build All Userspace Tools, VCN Plugins & Metal Driver

```bash
bash gpu-driver/scripts/build-all.sh
```

This builds `libvcnvt`, `mesboot`, `phxwake_fast` (including `phxwaked`), `phxhdmi`, `vcn_settle`, `icon_warmup`, `regdump96`, `StrixVCNDecoder`, `StrixVCNEncoder`, and `NVMTLDriver` (`--skip-vcn` and `--skip-nvmtl` are supported if you want to skip specific targets). To compile the Mesa/RADV Darwin backend yourself, follow [gpu-driver/userspace/mesa-patches/README.txt](gpu-driver/userspace/mesa-patches/README.txt) to apply all 12 patches, enable `-Dvideo-codecs=all` (for H.264/HEVC/AV1 hardware encode), and include the r156 Darwin `BO_HANDLES`-skip optimization.

### Step 3: Build the Three Core iGPU Kernel Extensions

```bash
zsh gpu-driver/kernel/PhxBringup/build.sh
zsh gpu-driver/kernel/PhxAccel/build.sh
make -C gpu-driver/kernel/StrixAMDFB
```

Build the generic helper kexts (`ItlXhciKick` and `PhxSleepPolicy`) as needed:

```bash
bash kexts-custom/ItlXhciKick/build.sh
bash kexts-custom/PhxSleepPolicy/build.sh
```

### Step 4: Fetch Standard Upstream OpenCore Kexts

```bash
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --fetch /tmp/strix-kexts
```

### Step 5: Self-Build `SimpleHDA` Audio Legally

Follow [kexts-custom/SimpleHDA-guide/README.md](kexts-custom/SimpleHDA-guide/README.md) to build `SimpleHDA.kext` locally from your own legally obtained Apple KDK and install `AppleHDAHALPlugIn.bundle`.

### Step 6: Deploy LaunchDaemons & Enable S4 Hibernation

Deploy the runtime scripts from `gpu-driver/scripts/` (`phxboot.sh`, `bringup5.sh`, `phxwake.sh`, `phxcppc.sh`, `phxgcg.sh`) and compiled binaries into `/Users/Shared/gpu/`, install the LaunchDaemon plists from `gpu-driver/launchd/`, and configure S4 hibernation:

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```

---

## 6. Audio, Wireless, EC & Troubleshooting Guide

### 6.1 Audio Codec (`alcid` & `DeviceProperties`)

- Identify your machine's HDA codec model (e.g., ALC256 / ALC257 / ALC295 / ALC287) and `Subsystem ID` under Windows or Linux;
- Set `alcid=XX` in `boot-args` (or set `layout-id` under your HDA PCI path in `DeviceProperties -> Add`);
- Apply the patch in [kexts-custom/AppleALC-1D05E004/README.md](kexts-custom/AppleALC-1D05E004/README.md) **only** if your hardware uses the exact Realtek ALC256 `1D05:E004` subsystem as the reference laptop; all other machines should use stock upstream `AppleALC.kext`.

### 6.2 Wi-Fi & Bluetooth (Intel vs. MediaTek / Qualcomm)

- **Intel AX210 / AX200 (Recommended)**: Fully supported. Follow [kexts-custom/ForbiddenItlwm-r149/README.md](kexts-custom/ForbiddenItlwm-r149/README.md) and [kexts-custom/IntelBluetoothFirmware-r128/README.md](kexts-custom/IntelBluetoothFirmware-r128/README.md) to build native Wi-Fi 6E, verified AWDL/AirDrop, and S4 Bluetooth resume support, and add `built-in = <01>` under the NIC's PCI path in `DeviceProperties`. Bidirectional AirDrop is verified on real hardware over a standard 5GHz router; 5GHz channel `149@80MHz` is recommended, avoiding single-BA-slot contention from Universal Control on nearby Apple devices (wireless-only Instant Hotspot remains unimplemented due to non-Apple Wi-Fi hardware and AWDL boundaries).
- **MediaTek MT7922 / MT7925 or Qualcomm QCNCM865**: No mature open-source macOS 26 driver currently exists. If your board has a removable M.2 2230 Wi-Fi slot, swap in an Intel AX210; if soldered, use USB Ethernet/Wi-Fi and disable the Intel Wi-Fi/BT kexts in `config.plist`.

### 6.3 Embedded Controller (Why `-phxtongfangec` Is Disabled by Default)

- `PhxBringup 1.0.83-portable` **disables** TongFang/MECHREVO-specific EC MMIO access by default (`gEramPtr == nullptr`, `ec_thm = -1`) to avoid touching unknown EC registers on other brands (ASUS / Lenovo / HP / Minisforum / Beelink, etc.), which could cause fan glitches, dead keyboards, or sudden power-off;
- Without `-phxtongfangec`, all generic r156 optimizations remain fully active—WB GTT Fence (`debug.phx_wb_fence=1`), VBL gating (`debug.phx_vbl_gate_us=4500`, with non-Strix `lastScanoutPipe0Abs` phase fallback), VCN idle BAR0 zeroing (`debug.phxvcn_bar0_skips`), and 3-mode 4-tier adaptive DVFS (`debug.phx_dvfs_auto=1`). Adaptive DVFS safely defaults to Balanced mode (`ecMode=1`: Tier 0 `600 MHz / EPP 128`, Tier 1 `1600 MHz / EPP 64`, Tier 2 `2000 MHz / EPP 64`, Tier 3 `1800–2400 MHz / EPP 64`), and you can also switch profiles via `debug.phxcpu_mode` (`2` Silent / `3` Performance);
- Add `-phxtongfangec` to `boot-args` **only** if you have confirmed your motherboard uses a compatible TongFang EC register map.

### 6.4 Troubleshooting & Rescue Toggles

If your first bring-up hits a verbose boot hang, black screen, external display glitch, or resume failure, isolate layer by layer:

1. **Cannot reach desktop / panic during GPU driver load**:
   - Temporarily append `-v keepsyms=1 -phxbringupoff -phxfboff` to verify that your CPU core patches, ACPI tables, and base OpenCore boot reach a software-rendered desktop cleanly;
2. **Kernel boots, but internal display is black / corrupted / flickering**:
   - Keep `PhxBringup` enabled and temporarily add `-strixfboff` to check whether the framebuffer driver is the cause;
   - If desktop loads with bad colors or refresh glitches, test `-strixsdr`, `-strix8bit`, and `-strix60` in sequence;
3. **HDMI plug-in causes stutter or no signal on external monitor**:
   - Append `-strixnoext` to isolate the extended pipeline;
   - Once on the desktop, probe `PHX_HDMI_PORT=dig0..dig3` to find the correct physical port and save it in `/etc/strixarc/hdmi.conf`;
4. **Always keep a known-good rescue USB EFI**:
   - Test every `config.plist` edit or newly compiled kext from a USB flash drive before copying it to your internal EFI partition.
