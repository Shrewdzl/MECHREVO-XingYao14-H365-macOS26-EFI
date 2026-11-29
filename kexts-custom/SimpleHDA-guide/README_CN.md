# SimpleHDA 与 AppleHDAHALPlugIn 合规本地自建指南（macOS 26 Tahoe）

[English](README.md) | 简体中文

> **版权与许可声明**：本仓库刻意做到**零 Apple 闭源二进制分发**（不包含任何 `SimpleHDA.kext` 编译产物、`AppleHDA.kext` 二进制或 `AppleHDAHALPlugIn.bundle`）。用户须在本地从开源项目 `laobamac/SimpleHDA` 自行构建 `SimpleHDA.kext`，并仅通过个人 Apple Developer 账号下载的官方 Apple Kernel Debug Kit (KDK) 或合法持有的 macOS 安装包获取 Apple 音频组件。

## 为什么 macOS 26 需要此方案

从 macOS 26 (Tahoe) 起，Apple 从系统镜像中移除了传统 `AppleHDA` 内核驱动。`laobamac/SimpleHDA` 是一款基于 Lilu 的开源加载器，可在不破坏密封系统卷（SSV）且不重建 AuxKC 的前提下在内存中恢复原生 AppleHDA 音频栈，从而让标准的 `AppleALC.kext` 布局注入（`alcid=XX`）继续正常工作。

## 步骤 1：获取官方 Apple KDK / macOS 15 音频组件

1. 登录 [Apple Developer Downloads](https://developer.apple.com/download/all/) 并下载 macOS 15 (Sequoia) **Kernel Debug Kit (KDK)**（或从你合法持有的官方 macOS 15 安装器中提取）。
2. 严格按照 `laobamac/SimpleHDA` 的提取说明准备以下文件：
   - 来自 KDK 的 `AppleHDA` 家族 Mach-O 二进制（`IOHDAFamily`、`AppleHDAController`、`AppleHDAHardwareConfigDriver`、`DspFuncLib`、`AppleHDA`）。
   - Apple 官方签名的 `AppleHDAHALPlugIn.bundle`（用于安装至 `/Library/Audio/Plug-Ins/HAL/`）。

## 步骤 2：从源码本地构建 `SimpleHDA.kext`

```bash
git clone https://github.com/laobamac/SimpleHDA.git
cd SimpleHDA
# 按照上游 README 提供你合法获取的 Apple KDK / AppleHDA 输入文件，
# 并在本地编译 SimpleHDA.kext。
```

将本地构建好的 `SimpleHDA.kext` 复制到 `EFI/OC/Kexts/`，并确保在 `EFI/OC/config.plist -> Kernel -> Add` 中位于 `Lilu.kext` 和 `AppleALC.kext` 之后。

## 步骤 3：安装 `AppleHDAHALPlugIn.bundle`

将合法提取的 Apple 官方签名 `AppleHDAHALPlugIn.bundle` 安装至 `/Library/Audio/Plug-Ins/HAL/`，设置属主为 `root:wheel`、权限为 `0755`，然后重启 `coreaudiod` 或重启系统。

## OpenCore 前置配置与应急关闭开关

确认 `EFI/OC/config.plist` 中已设置以下选项：
- `Kernel -> Quirks -> DisableLinkeditJettison = true`
- `Lilu.kext`（1.7.2+）与 `AppleALC.kext`（1.9.8+）启用且排在 `SimpleHDA.kext` 之前
- `boot-args` 中包含 `alcid=XX`（例如 MECHREVO 星耀 ALC256 `1D05:E004` 使用 `alcid=21`）
- **应急关闭开关**：若在引导阶段需临时禁用 `SimpleHDA` 而不想修改 `config.plist`，可在 `boot-args` 中追加 `-shdaoff`。
