# Third-Party Notices & Upstream Attributions

This repository builds upon, integrates with, or provides patches/guides for the following third-party open-source and source-available projects. All original copyrights, license texts, and mandatory notices belong to their respective authors.

## 1. NullMoth Systems (`PhxAccel` & `NVMTLDriver`)

- **Upstream**: NullMoth Systems (<https://nullmothsystems.com>)
- **Paths in this repository**:
  - `gpu-driver/kernel/PhxAccel/` (see [gpu-driver/kernel/PhxAccel/LICENSE.PolyForm-NC](gpu-driver/kernel/PhxAccel/LICENSE.PolyForm-NC))
  - `gpu-driver/userspace/NVMTLDriver/` (see [gpu-driver/userspace/NVMTLDriver/LICENSE](gpu-driver/userspace/NVMTLDriver/LICENSE))
- **License**: PolyForm Noncommercial License 1.0.0 (<https://polyformproject.org/licenses/noncommercial/1.0.0>)
- **Mandatory Upstream Notice**:

Required Notice: Copyright (c) 2026 NullMoth Systems (https://nullmothsystems.com)

## 2. Asada8851 / StrixArc

- **Upstream**: <https://github.com/Asada8851/StrixArc>
- **Usage**: Strix Point display/framebuffer, HDMI bring-up concepts, and macOS Tahoe graphics integration (`gpu-driver/kernel/StrixAMDFB/`, `gpu-driver/userspace/phxhdmi/`, scripts).
- **License**: MIT / GPL-2.0-only (dual-licensed upstream).

## 3. luuumi-dev / nullarc

- **Upstream**: <https://github.com/luuumi-dev/nullarc>
- **Usage**: `PhxBringup`, `mesboot`, RDNA 3 / 3.5 bring-up architecture, and Phoenix/Strix Point kernel ABI (`gpu-driver/kernel/PhxBringup/`, `gpu-driver/userspace/mesboot/`, `gpu-driver/common/include/`).
- **License**: MIT / GPL-2.0-only (dual-licensed upstream).

## 4. Mesa / Cobalt64 (RADV Darwin Backend & `Navi48NativeABI.h`)

- **Upstream**:
  - Mesa 3D Graphics Library: <https://gitlab.freedesktop.org/mesa/mesa>
  - Cobalt64 / RADV Darwin backend: <https://github.com/Cobalt64>
- **Usage**: RADV Strix Point (GFX1150) Darwin patches (`gpu-driver/userspace/mesa-patches/`) and `N48N` user-client ABI definitions in `gpu-driver/kernel/PhxBringup/PhxNativeABI.h`.
- **License**: MIT (Mesa / Linux DRM UAPI headers) and BSD-3-Clause (`Navi48NativeABI.h`, Copyright (c) 2026 the Navi48 project).

## 5. Acidanthera (`OpenCorePkg`, `Lilu`, `AppleALC`, `VirtualSMC`, `BlueToolFixup`, `RestrictEvents`, `AMFIPass`, etc.)

- **Upstream**: <https://github.com/acidanthera>
- **Usage**:
  - OpenCore EFI configuration templates and upstream kext catalog (`efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh`).
  - Unified diff patch against `acidanthera/AppleALC` (`kexts-custom/AppleALC-1D05E004/`, see [kexts-custom/AppleALC-1D05E004/LICENSE](kexts-custom/AppleALC-1D05E004/LICENSE)).
- **License**: BSD-3-Clause.

## 6. retropineaple / ForbiddenItlwm

- **Upstream**: <https://github.com/retropineaple/ForbiddenItlwm>
- **Usage**: Unified diff patch (`kexts-custom/ForbiddenItlwm-r149/patch_v0.7.0-beta.3.diff`) against `v0.7.0-beta.3` (`5271d05`) for macOS 26 Intel Wi-Fi (WPA3), two-way AWDL/AirDrop, wireless Instant Hotspot, and S4 sleep guard (`ForbiddenItlwm` & `BTLEAdvFixup 0.9.12`). No closed-source Intel firmware blobs are redistributed.
- **License**: GNU General Public License v2.0 (see [kexts-custom/ForbiddenItlwm-r149/LICENSE](kexts-custom/ForbiddenItlwm-r149/LICENSE)).

## 7. lshbluesky / IntelBluetoothFirmware

- **Upstream**: <https://github.com/lshbluesky/IntelBluetoothFirmware> (originally OpenIntelWireless)
- **Usage**: Unified diff patch (`kexts-custom/IntelBluetoothFirmware-r128/intelbt_s4_fix_r128.patch`) improving Intel AX210 Bluetooth S4 hibernation resume reliability. No closed-source Intel firmware blobs are redistributed.
- **License**: GNU General Public License v3.0 (see [kexts-custom/IntelBluetoothFirmware-r128/LICENSE](kexts-custom/IntelBluetoothFirmware-r128/LICENSE)).

## 8. laobamac / SimpleHDA

- **Upstream**: <https://github.com/laobamac/SimpleHDA>
- **Usage**: Referenced exclusively in [kexts-custom/SimpleHDA-guide/README.md](kexts-custom/SimpleHDA-guide/README.md) so users can locally build `SimpleHDA.kext` from their own legally obtained Apple KDK. Zero Apple proprietary binaries (`SimpleHDA` binary or `AppleHDAHALPlugIn.bundle`) are included in this repository.
- **License**: Per upstream repository terms; Apple KDK components remain subject to Apple's SDK/KDK license agreement.

## 9. VoodooI2C (`VoodooI2C`, `VoodooGPIO`, `VoodooI2CHID`, `VoodooInput`)

- **Upstream**: <https://github.com/VoodooI2C/VoodooI2C>
- **Usage**: Referenced in the upstream kext catalog (`efi/generic-strix-point/scripts/fetch-thirdparty-kexts.sh`) and board configuration for I2C HID touchpads.
- **License**: GPL-2.0 / BSD-3-Clause (per upstream component licenses).

## 10. AMD `linux-firmware` (`amdgpu`)

- **Upstream**: <https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git>
- **Usage**: **Not bundled** in this repository. Users download verified Strix Point firmware blobs locally via [gpu-driver/scripts/fetch-amdgpu-fw.sh](gpu-driver/scripts/fetch-amdgpu-fw.sh).
- **License**: AMD Redistributable Firmware License (`LICENSE.amdgpu` / `WHENCE` in upstream `linux-firmware`).

## 11. FFmpeg

- **Upstream**: <https://ffmpeg.org> / <https://git.ffmpeg.org/ffmpeg.git>
- **Usage**: Referenced for VCN 4.0.5 hardware video decode verification workflows and bitstream payload generation (`gpu-driver/userspace/vcn_settle/gen_payload.sh`). No FFmpeg binaries or source files are bundled.
- **License**: LGPL-2.1+ / GPL-2.0+.

## 12. AMD-OSX (`AMD_Vanilla`) & corpnewt (`GenSMBIOS`, `SSDTTime`)

- **Upstream**:
  - AMD-OSX / AMD_Vanilla: <https://github.com/AMD-OSX/AMD_Vanilla>
  - corpnewt / GenSMBIOS: <https://github.com/corpnewt/GenSMBIOS>
  - corpnewt / SSDTTime: <https://github.com/corpnewt/SSDTTime>
- **Usage**: Kernel patch definitions for Ryzen CPU core-count patching (`efi/generic-strix-point/scripts/set-cpu-cores.py`) and user workflow tooling references.
- **License**: BSD-3-Clause / MIT.
