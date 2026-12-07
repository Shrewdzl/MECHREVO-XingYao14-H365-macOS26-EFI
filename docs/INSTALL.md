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
shasum -a 256 -c EFI-mechrevo-xingyao14-h365-v1.0-preview.zip.sha256
unzip EFI-mechrevo-xingyao14-h365-v1.0-preview.zip
cd EFI-mechrevo-xingyao14-h365-v1.0-preview
shasum -a 256 -c SHA256SUMS.txt
```

The archive contains OpenCore with the `lenovo-mmio-split` patch, the five board SSDTs, `PhxBringup.kext` and the other kexts already configured. `SimpleHDA.kext` is not included and is disabled in `config.plist`, so the EFI boots without it.

## 3. Fill In Your Own SMBIOS

Generate serials for `MacBookPro16,1` with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and replace the placeholders in `EFI/OC/config.plist → PlatformInfo → Generic`:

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

`PhxBringup.kext` and the required OpenCore settings are already in this EFI. After the first boot into macOS, download the driver package from [strix-point-radeon-macos Releases](https://github.com/Shrewdzl/strix-point-radeon-macos/releases) and run:

```bash
shasum -a 256 -c strix-point-radeon-macos-v1.0-preview.tar.gz.sha256
tar -xzf strix-point-radeon-macos-v1.0-preview.tar.gz
cd strix-point-radeon-macos-release-pkg
sudo ./install.sh install --pkg-root . --dry-run
sudo ./install.sh install --pkg-root .
```

Add `--with-hdmi` to the last command to enable the HDMI port (the default port mapping matches this laptop). Reboot afterwards. More options: [driver installation guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/INSTALL.md).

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
| `phxdebug=1` | Required by the GPU driver |
| `-phxtongfangec` | Lets the GPU driver read this model's embedded controller |
| `-amfipassbeta ipc_control_port_options=0` | Required by `AMFIPass` on macOS 26 |
| `amfi=0x80 amfi_get_out_of_my_way=0x1` | Relax AMFI checks (the generic template does not use these) |
| `alcid=21` | Audio layout for ALC256 `1D05:E004` |
| `-btlfxallowanyaddr -btleadv -itlawdl… itlwm_lqmint=15` | Wi-Fi / Bluetooth / AirDrop options for the patched `ForbiddenItlwm` and `BTLEAdvFixup` |

Relaxing AMFI lowers system security. It is needed here to load the GPU userspace components, which are not signed by Apple.

Something not working? See [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
