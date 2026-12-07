# ItlXhciKick

[English](README.md) | 简体中文

一个小型 IOKit kext，每 1 ms 处理一次 AMD Strix Point xHCI 传输事件环，用于消除 macOS 26 上 USB 鼠标和键盘约 2 秒的卡顿。

## 构建

需要 Xcode 或 Command Line Tools（`clang++` 与 `Kernel.framework` 头文件）。

```bash
./build.sh
# 或指定 SDK：
SDK_PATH=/Library/Developer/CommandLineTools/SDKs/MacOSX15.5.sdk ./build.sh
```

产物位于 `build/ItlXhciKick.kext`。复制到 `EFI/OC/Kexts/`，并确认 `Kernel → Add` 中对应条目已启用。
