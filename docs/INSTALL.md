# Installation (MECHREVO XingYao 14)

English | [简体中文](INSTALL_CN.md)

This guide is for the **MECHREVO XingYao 14 with Ryzen AI 9 H 365** only. For other machines see [PORTING.md](PORTING.md).

## 1. BIOS Settings

| Setting | Value |
|---|---|
| Secure Boot | Disabled |
| Fast Boot | Disabled |
| UMA Frame Buffer Size | Auto or 4 GB |
| SVM / Virtualization | Optional (does not conflict with the EFI) |

## 2. Download and Verify the EFI

Download the zip and `.sha256` file from [Releases](https://github.com/Shrewdzl/MECHREVO-XingYao14-H365-macOS26-EFI/releases):

```bash
shasum -a 256 -c EFI-mechrevo-xingyao14-h365-v1.1-preview.zip.sha256
unzip EFI-mechrevo-xingyao14-h365-v1.1-preview.zip
cd EFI-mechrevo-xingyao14-h365-v1.1-preview
shasum -a 256 -c SHA256SUMS.txt
```

The archive contains OpenCore with the `lenovo-mmio-split` patch, the five board SSDTs, `PhxBringup.kext` (`1.0.83`), the updated wireless/Bluetooth kexts (`ForbiddenItlwm 0.7.0-beta.3`, `BTLEAdvFixup 0.9.12`, `BlueToolFixup 2.7.3`, `IntelBluetoothFirmware 2.5.3` with 2026-09-23 AX210 firmware), and `PostInstall/` helper scripts. `SimpleHDA.kext` is not included and is disabled in `config.plist`, so the EFI boots immediately without errors.

## 3. Fill In Your Own SMBIOS

The prebuilt `EFI/OC/config.plist` includes valid sanitized placeholders so you can boot into the installer and desktop right away. Before signing in to iCloud or the App Store, generate unique serials for `MacBookPro16,1` with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and replace the placeholders under `EFI/OC/config.plist → PlatformInfo → Generic`:

| Key | Placeholder |
|---|---|
| `SystemSerialNumber` | `C02XXXXXXXXX` |
| `MLB` | `C0200000000000000` |
| `SystemUUID` | `00000000-0000-0000-0000-000000000000` |
| `ROM` | `112233445566` (use your own 6-byte value) |

Do not sign in to iCloud or the App Store with the placeholders.

> [!IMPORTANT]
> Keep `phxdebug=1` and `-phxtongfangec` in `boot-args`. `phxdebug=1` is required to start the GPU; `-phxtongfangec` lets the GPU driver follow this laptop's performance mode through its embedded controller.

## 4. Boot and Install macOS

Copy the `EFI` folder to a USB drive (or to the internal EFI partition once you have confirmed it boots) and install macOS 26 as usual.

## 5. Install the GPU Driver

`PhxBringup.kext` and the required OpenCore settings are already in this EFI. After the first boot into macOS, open Terminal in the unzipped EFI folder and run the one-command helper:

```bash
./PostInstall/install_gpu.sh
```

It checks the current directory and `~/Downloads/` for `strix-point-radeon-macos-v1.1-preview.tar.gz`, downloads the archive and `.sha256` from [strix-point-radeon-macos Releases (`v1.1-preview`)](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) if not already present, verifies SHA-256, installs the GPU driver, and configures S4 hibernation. Add `--with-hdmi` to enable external HDMI output, or `--pkg /path/to/strix-point-radeon-macos-v1.1-preview.tar.gz` for offline installs.

Manual equivalent:

```bash
shasum -a 256 -c strix-point-radeon-macos-v1.1-preview.tar.gz.sha256
tar -xzf strix-point-radeon-macos-v1.1-preview.tar.gz
cd strix-point-radeon-macos-v1.1-preview
sudo ./install.sh
```

Reboot afterwards (perform one full power-off and cold boot if you also updated `IntelBluetoothFirmware.kext`, so the 2026-09-23 AX210 firmware loads into Bluetooth RAM). After rebooting, you can verify GPU, Metal, VCN, Wi-Fi/AWDL, and Bluetooth in one command:

```bash
./PostInstall/check_system.sh
```

More GPU driver options: [driver installation guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/INSTALL.md).

## 6. Enable Hibernation

This laptop has no S3 sleep. The EFI forces sleep to hibernation (S4); set macOS to match:

```bash
sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
```

## 7. Optional: Speakers and Microphone

1. Build `SimpleHDA.kext` and obtain `AppleHDAHALPlugIn.bundle` yourself, following [kexts-custom/SimpleHDA-guide](../kexts-custom/SimpleHDA-guide/README.md).
2. Copy `SimpleHDA.kext` to `EFI/OC/Kexts/` and set its entry in `config.plist → Kernel → Add` to `Enabled = true`.
3. Install `AppleHDAHALPlugIn.bundle` to `/Library/Audio/Plug-Ins/HAL/` and reboot.

## Boot-args in This EFI

| Boot-arg | Purpose |
|---|---|
| `keepsyms=1` | Keeps panic symbols and enables `BTLEAdvFixup` APFS verification hook sharing |
| `phxdebug=1` | Required by the GPU driver |
| `-phxtongfangec` | Lets the GPU driver read this model's embedded controller |
| `-amfipassbeta ipc_control_port_options=0` | Required by `AMFIPass` on macOS 26 |
| `amfi=0x80 amfi_get_out_of_my_way=0x1` | Relax AMFI checks (the generic template does not use these) |
| `alcid=21` | Audio layout for ALC256 `1D05:E004` |
| `-btlfxallowanyaddr -btlfxa2dpcheck` | Intel Bluetooth enablement + `BlueToolFixup 2.7.3` Fast-Connect A2DP audio fix |
| `-btleadv itlwm_lqmint=15 -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist -itlwmwpa3` | `ForbiddenItlwm 0.7.0-beta.3` + `BTLEAdvFixup 0.9.12` (AWDL/AirDrop defaults built in, fast BLE discovery, wireless Instant Hotspot, WPA3-Personal) |

Relaxing AMFI lowers system security. It is needed here to load the GPU userspace components, which are not signed by Apple.

Something not working? See [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
