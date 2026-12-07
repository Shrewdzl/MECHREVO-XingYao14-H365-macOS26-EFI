# 自行编译 SimpleHDA（macOS 26）

[English](README.md) | 简体中文

> [!NOTE]
> 本仓库不含任何 Apple 二进制（`SimpleHDA.kext` 编译产物、`AppleHDA` 二进制或 `AppleHDAHALPlugIn.bundle`）。请从开源项目 [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA) 自行编译 `SimpleHDA.kext`，Apple 音频组件只从你自己的 Apple Developer 下载或合法持有的 macOS 安装器中获取。

## 为什么需要

macOS 26 不再附带 `AppleHDA` 内核驱动。SimpleHDA 是一个开源 Lilu 插件，可在不修改密封系统卷的情况下在内存中加载 AppleHDA 音频栈，使 AppleALC 布局（`alcid=XX`）继续可用。

## 1. 获取 Apple 组件

1. 在 [Apple Developer Downloads](https://developer.apple.com/download/all/) 下载 macOS 15 (Sequoia) **Kernel Debug Kit**，或使用你持有的 macOS 15 安装器。
2. 按 SimpleHDA 的说明提取 AppleHDA 系列二进制（`IOHDAFamily`、`AppleHDAController`、`AppleHDAHardwareConfigDriver`、`DspFuncLib`、`AppleHDA`）以及 Apple 签名的 `AppleHDAHALPlugIn.bundle`。

## 2. 编译 `SimpleHDA.kext`

```bash
git clone https://github.com/laobamac/SimpleHDA.git
cd SimpleHDA
# 按上游 README 提供 Apple 组件并编译
```

将 `SimpleHDA.kext` 复制到 `EFI/OC/Kexts/`，在 `Kernel → Add` 中排在 `Lilu.kext` 与 `AppleALC.kext` 之后，并启用。

## 3. 安装 `AppleHDAHALPlugIn.bundle`

复制到 `/Library/Audio/Plug-Ins/HAL/`，属主 `root:wheel`、权限 `0755`，然后重启（或重启 `coreaudiod`）。

## OpenCore 检查清单

- `Kernel → Quirks → DisableLinkeditJettison = true`
- `Lilu.kext` 1.7.2+ 与 `AppleALC.kext` 1.9.8+ 先于 `SimpleHDA.kext` 加载
- `boot-args` 中有 `alcid=XX`（机械革命 星耀 14 为 `alcid=21`）
- 如需禁用 SimpleHDA 而不改动其 kext 条目，在 `boot-args` 中加入 `-shdaoff`
