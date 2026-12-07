# 通用 Strix Point OpenCore 模板

[English](README.md) | 简体中文

面向 macOS 26 下 AMD Ryzen AI 300 系列（Strix Point）笔记本与 Mini PC 的通用起点，已移除板级 ACPI 补丁、PCI 路径与声卡设置。

## 内容

| 路径 | 用途 |
|---|---|
| `EFI/OC/config.plist` | 模板配置，SMBIOS 为占位值；kext 条目标注为 upstream / build / self-build |
| `EFI/OC/ACPI/` | `SSDT-EC-USBX-LAPTOP` 与 `SSDT-S3-FAKE`（`.dsl` 源码在 `dsl/`） |
| `scripts/set-cpu-cores.py` | 将 AMD Vanilla 核心数补丁设为 8、10、12 或 16 核 |
| `scripts/fetch-thirdparty-kexts.sh` | 列出或下载标准上游 kext |

## 步骤

```bash
python3 scripts/set-cpu-cores.py 10 --dry-run
python3 scripts/set-cpu-cores.py 10
bash scripts/fetch-thirdparty-kexts.sh --list
```

然后生成你自己的 `SSDT-PLUG-ALT.aml` 与 SMBIOS，填入 PCI 路径，再安装 GPU 驱动。完整流程见 [docs/PORTING_CN.md](../../docs/PORTING_CN.md)。
