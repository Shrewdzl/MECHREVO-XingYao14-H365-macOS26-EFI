# ItlXhciKick

[English](README.md) | 简体中文

轻量级 IOKit 内核扩展，以 1 ms 周期定期排空 AMD Strix Point xHCI 传输事件环，防止在 macOS 26 上出现约 2 秒的 USB 鼠标/键盘输入卡顿。

## 构建方式

前置依赖：已安装提供 `clang++` 与 `Kernel.framework` 头文件的 macOS Command Line Tools（或 Xcode）。

```bash
./build.sh
```

如需显式指定特定 macOS SDK 路径：

```bash
SDK_PATH=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk ./build.sh
```

编译输出为 `build/ItlXhciKick.kext`。将其复制到 `EFI/OC/Kexts/` 并确认在 `EFI/OC/config.plist` 中已启用该条目。
