# 从源码构建

[English](BUILD.md) | 简体中文

[Release EFI](INSTALL_CN.md) 已包含机械革命 星耀 14 所需的全部二进制。只有在需要审计二进制、修改补丁或为其他机型组装 EFI 时才需要从源码构建。

环境要求：安装了 Xcode Command Line Tools（或 Xcode）的 macOS、Python 3、Git。

## 1. GPU 驱动

GPU 驱动的主仓库是 [strix-point-radeon-macos](https://github.com/Shrewdzl/strix-point-radeon-macos)，提供统一的构建脚本和安装器，见其[构建指南](https://github.com/Shrewdzl/strix-point-radeon-macos/blob/main/docs/BUILD_CN.md)。本仓库的 `gpu-driver/` 是同一驱动的源码快照，也可直接构建：

```bash
bash gpu-driver/scripts/fetch-amdgpu-fw.sh             # 下载 AMD 固件到 /Users/Shared/gpu/fw 并校验 SHA-256
bash gpu-driver/scripts/build-all.sh                   # 用户态工具、视频插件、Metal 插件
zsh  gpu-driver/kernel/PhxBringup/build.sh
zsh  gpu-driver/kernel/PhxAccel/build.sh
make -C gpu-driver/kernel/StrixAMDFB
```

`build-all.sh` 支持 `--skip-vcn` 与 `--skip-nvmtl`，可跳过视频插件或 Metal 插件。Mesa RADV 需单独构建，见 [`gpu-driver/userspace/mesa-patches/README.txt`](../gpu-driver/userspace/mesa-patches/README.txt)。

## 2. 自定义 kext

| kext | 构建方式 |
|---|---|
| `ItlXhciKick.kext` | `bash kexts-custom/ItlXhciKick/build.sh` |
| `PhxSleepPolicy.kext` | `MACKERNELSDK=/path/to/MacKernelSDK bash kexts-custom/PhxSleepPolicy/build.sh` |
| `AppleALC.kext`（ALC256 `1D05:E004`） | 上游 + 补丁，见 [AppleALC-1D05E004](../kexts-custom/AppleALC-1D05E004/README_CN.md) |
| `ForbiddenItlwm.kext`、`BTLEAdvFixup.kext` | 上游 + 补丁，见 [ForbiddenItlwm](../kexts-custom/ForbiddenItlwm-r149/README_CN.md) |
| `IntelBluetoothFirmware.kext` | 上游 + 补丁，见 [IntelBluetoothFirmware](../kexts-custom/IntelBluetoothFirmware-r128/README_CN.md) |
| `SimpleHDA.kext` | 只能自行编译，见 [SimpleHDA 自编译指南](../kexts-custom/SimpleHDA-guide/README_CN.md) |

## 3. 上游 kext

```bash
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --list
bash efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh --fetch /tmp/strix-kexts
```

包含 Lilu、VirtualSMC、AMFIPass、RestrictEvents、BlueToolFixup、VoodooI2C、VoodooPS2Controller 等标准 kext。

## 4. 带 lenovo-mmio-split 补丁的 OpenCore

本机固件报告了一个非常大的运行时 MMIO 区域，原版 OpenCore 可能卡在 `ExitBootServices`。Release EFI 使用的 OpenCore 在 MMIO 去虚拟化时会拆分此类区域，而不是跳过。请保持 `config.plist` 中的以下 Quirks：`DevirtualiseMmio = true`、`RebuildAppleMemoryMap = true`、`SyncRuntimePermissions = true`、`SetupVirtualMap = false`、`DiscardHibernateMap = true`。

该 OpenCore 补丁本身尚未发布到本仓库。在此之前，请从 Release 压缩包中取用 `BOOTx64.efi`、`OpenCore.efi` 与 `OpenRuntime.efi`。

## 5. 组装 EFI

1. 以 `efi/board-mechrevo-xingyao-h365/config.plist`（本机型）或 `efi/generic-strix-point/EFI/OC/config.plist`（其他机型）为基础。
2. 将对应 `ACPI/` 目录中的 `.aml` 文件复制到 `EFI/OC/ACPI/`。
3. 把全部 kext 放入 `EFI/OC/Kexts/`，与 `Kernel → Add` 中的条目一致。
4. 替换 SMBIOS 占位值。

## 参与贡献

提交 PR 前请运行 `tools/` 下的审计脚本，它会检查个人信息、禁止提交的二进制、plist/shell/Python 语法、许可声明与文档链接。
