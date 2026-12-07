# PhxSleepPolicy

[English](README.md) | 简体中文

在 `IOPMrootDomain` 中（早于 `X86PlatformPlugin`）注册睡眠策略处理程序，让没有可用 S3 的 AMD Phoenix / Strix Point 笔记本始终进入 **S4 休眠**，而不是进入无法唤醒的睡眠状态。

## 前置条件

1. `EFI/OC/ACPI/` 中有 `SSDT-S3-FAKE.aml`。
2. macOS 电源设置：

   ```bash
   sudo pmset -a hibernatemode 25 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0
   ```

## 构建

```bash
git clone https://github.com/acidanthera/MacKernelSDK.git
MACKERNELSDK="$PWD/MacKernelSDK" ./build.sh
```

产物位于 `build/PhxSleepPolicy.kext`。复制到 `EFI/OC/Kexts/`，并紧跟在 `Lilu.kext` 之后加载。
