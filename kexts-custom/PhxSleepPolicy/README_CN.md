# PhxSleepPolicy

[English](README.md) | 简体中文

在 `X86PlatformPlugin` 之前向 `IOPMrootDomain` 注册睡眠策略处理器，确保仅支持 Modern Standby（固件缺少可用 S3）的 AMD Phoenix / Strix Point 笔记本始终进入 **S4 休眠**（`pmset hibernatemode 25`），而非无法唤醒的 S3 深度空闲状态。

## 前置条件

1. 在 `EFI/OC/ACPI/` 中配合使用 `SSDT-S3-FAKE.aml`。
2. 配置 macOS 电源管理策略：
   ```bash
   sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
   ```
3. 克隆 [acidanthera/MacKernelSDK](https://github.com/acidanthera/MacKernelSDK)。

## 构建方式

```bash
git clone https://github.com/acidanthera/MacKernelSDK.git
MACKERNELSDK="$PWD/MacKernelSDK" ./build.sh
```

编译输出为 `build/PhxSleepPolicy.kext`。将其复制到 `EFI/OC/Kexts/`，并在 `config.plist` 中紧随 `Lilu.kext` 之后加载。
