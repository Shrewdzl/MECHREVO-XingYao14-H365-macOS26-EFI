# Building from Source

English | [简体中文](BUILD_CN.md)

The [release EFI](INSTALL.md) already contains every binary needed for the MECHREVO XingYao 14. Build from source to audit the binaries, change patches, or assemble an EFI for another machine.

Requirements: macOS with Xcode Command Line Tools (or Xcode), Python 3, Git.

## 1. GPU Driver

The maintained home of the GPU driver, with a single build script and installer, is [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos) — see its [build guide](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/BUILD.md). The `gpu-driver/` directory here is a source snapshot of the same driver and can be built directly:

```bash
bash gpu-driver/scripts/fetch-amdgpu-fw.sh             # AMD firmware to /Users/Shared/gpu/fw, SHA-256 verified
bash gpu-driver/scripts/build-all.sh                   # userspace tools, video plugins, Metal plugin
zsh  gpu-driver/kernel/PhxBringup/build.sh
zsh  gpu-driver/kernel/PhxAccel/build.sh
make -C gpu-driver/kernel/StrixAMDFB
```

`build-all.sh` accepts `--skip-vcn` and `--skip-nvmtl` to leave out the video plugins or the Metal plugin. Mesa RADV is built separately, see [`gpu-driver/userspace/mesa-patches/README.txt`](../gpu-driver/userspace/mesa-patches/README.txt).

## 2. Custom Kexts

| Kext | Build |
|---|---|
| `ItlXhciKick.kext` | `bash kexts-custom/ItlXhciKick/build.sh` |
| `PhxSleepPolicy.kext` | `MACKERNELSDK=/path/to/MacKernelSDK bash kexts-custom/PhxSleepPolicy/build.sh` |
| `AppleALC.kext` (ALC256 `1D05:E004`) | Upstream + patch, see [AppleALC-1D05E004](../kexts-custom/AppleALC-1D05E004/README.md) |
| `ForbiddenItlwm.kext`, `BTLEAdvFixup.kext` | Upstream + patch, see [ForbiddenItlwm](../kexts-custom/ForbiddenItlwm-r149/README.md) |
| `IntelBluetoothFirmware.kext` | Upstream + patch, see [IntelBluetoothFirmware](../kexts-custom/IntelBluetoothFirmware-r128/README.md) |
| `SimpleHDA.kext` | Self-build only, see [SimpleHDA-guide](../kexts-custom/SimpleHDA-guide/README.md) |

## 3. Upstream Kexts

```bash
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --fetch /tmp/strix-kexts
```

This covers Lilu, VirtualSMC, AMFIPass, RestrictEvents, BlueToolFixup, VoodooI2C, VoodooPS2Controller and the other standard kexts.

## 4. OpenCore with `lenovo-mmio-split`

On this laptop, stock OpenCore can hang at `ExitBootServices` because the firmware reports one very large runtime MMIO region. The release EFI uses an OpenCore build whose MMIO devirtualisation splits such regions instead of skipping them. Keep these quirks as in `config.plist`: `DevirtualiseMmio = true`, `RebuildAppleMemoryMap = true`, `SyncRuntimePermissions = true`, `SetupVirtualMap = false`, `DiscardHibernateMap = true`.

The OpenCore patch itself is not yet published in this repository. Until it is, take `BOOTx64.efi`, `OpenCore.efi` and `OpenRuntime.efi` from the release archive.

## 5. Assemble the EFI

1. Start from `efi/board-mechrevo-xingyao-h365/config.plist` (this model) or `efi/generic-strix-point/EFI/OC/config.plist` (other machines).
2. Copy the `.aml` files from the matching `ACPI/` directory to `EFI/OC/ACPI/`.
3. Put all kexts in `EFI/OC/Kexts/`, matching the entries in `Kernel → Add`.
4. Replace the SMBIOS placeholders.

## Contributing

Run the audit script in `tools/` before opening a pull request. It checks for personal data, forbidden binaries, plist/shell/Python syntax, license notices and documentation links.
