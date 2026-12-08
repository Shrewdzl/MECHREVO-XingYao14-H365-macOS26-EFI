#!/usr/bin/env bash
set -euo pipefail

CATALOG_ROWS=(
  "Lilu.kext|https://github.com/acidanthera/Lilu|1.7.2+|BSD-3-Clause|Core kernel patcher (required)"
  "VirtualSMC.kext|https://github.com/acidanthera/VirtualSMC|1.3.7+|BSD-3-Clause|SMC emulator; also provides SMCBatteryManager.kext"
  "SMCBatteryManager.kext|https://github.com/acidanthera/VirtualSMC|1.3.7+|BSD-3-Clause|Bundled in VirtualSMC release archive"
  "AppleALC.kext|https://github.com/acidanthera/AppleALC|1.9.8+|BSD-3-Clause|Audio codec injector; see kexts-custom/AppleALC-1D05E004 for ALC256 patch"
  "AMFIPass.kext|https://github.com/dhinakg/AMFIPass|1.4.1+|BSD-3-Clause|AMFI bypass helper for macOS 26 (requires -amfipassbeta)"
  "ECEnabler.kext|https://github.com/1Revenger1/ECEnabler|1.0.6+|BSD-3-Clause|Allows reading >8-bit EC fields without manual battery ACPI patches"
  "NVMeFix.kext|https://github.com/acidanthera/NVMeFix|1.1.3+|BSD-3-Clause|NVMe power management and stability improvements"
  "RestrictEvents.kext|https://github.com/acidanthera/RestrictEvents|1.1.7+|BSD-3-Clause|CPU branding (revcpuname) and macOS software update compatibility"
  "AppleMCEReporterDisabler.kext|https://github.com/AMD-OSX/AMD_Vanilla|1.2.0|BSD-3-Clause|Disables AppleIntelMCEReporter on AMD CPUs"
  "VoodooPS2Controller.kext|https://github.com/acidanthera/VoodooPS2|2.3.7+|GPL-2.0|PS/2 keyboard driver + VoodooInput.kext plugin"
  "VoodooI2C.kext|https://github.com/VoodooI2C/VoodooI2C|2.9.1+|GPL-2.0|I2C controller + VoodooGPIO (AMDI0030) + VoodooI2CHID touchpad"
  "BlueToolFixup.kext|https://github.com/acidanthera/BrcmPatchRAM|2.7.3+|BSD-3-Clause|Required for Intel Bluetooth stack and A2DP fast-connect on macOS 12+ / 26"
  "OpenCorePkg (EFI binaries)|https://github.com/acidanthera/OpenCorePkg|1.0.6+|BSD-3-Clause|OpenRuntime.efi, ResetNvramEntry.efi, OpenShell.efi (apply lenovo-mmio-split if needed)"
  "OpenHfsPlus.efi|https://github.com/acidanthera/OcBinaryData|latest|BSD-3-Clause|HFS+ UEFI driver from OcBinaryData/Drivers"
)

CUSTOM_ROWS=(
  "PhxBringup.kext|gpu-driver/|AMD Strix Point / RDNA 3.5 graphics bring-up driver"
  "PhxSleepPolicy.kext|kexts-custom/PhxSleepPolicy/|Modern Standby -> S4 hibernation sleep policy"
  "ItlXhciKick.kext|kexts-custom/ItlXhciKick/|AMD xHCI 1 ms transfer event drain (fixes USB input lag)"
  "ForbiddenItlwm.kext + BTLEAdvFixup.kext|kexts-custom/ForbiddenItlwm-r149/|Intel Wi-Fi + AWDL AirDrop patch on retropineaple/ForbiddenItlwm"
  "IntelBluetoothFirmware.kext|kexts-custom/IntelBluetoothFirmware-r128/|Intel BT S4 wake fix patch on lshbluesky/IntelBluetoothFirmware"
  "AppleALC.kext (patched)|kexts-custom/AppleALC-1D05E004/|Optional ALC256 subsystem 1D05:E004 mic/speaker layout 21 patch"
  "SimpleHDA.kext|kexts-custom/SimpleHDA-guide/|Self-build guide from laobamac/SimpleHDA + Apple KDK (no closed-source binaries bundled)"
)

print_usage() {
  printf "Usage: %s [--list | --fetch <output_dir>]\n" "$0"
  printf "  --list                Print upstream repositories and recommended versions (default)\n"
  printf "  --fetch <output_dir>  Download latest GitHub Release zip archives for Acidanthera/open-source kexts\n"
}

print_catalog() {
  printf "=== Standard Upstream Open-Source Kexts & UEFI Drivers ===\n\n"
  printf "%-32s %-48s %-10s %-14s %s\n" "Artifact" "Upstream Repository" "Version" "License" "Notes"
  printf "%-32s %-48s %-10s %-14s %s\n" "--------" "-------------------" "-------" "-------" "-----"
  local row_entry kext_name repo_url rec_version license_id item_notes
  for row_entry in "${CATALOG_ROWS[@]}"; do
    IFS='|' read -r kext_name repo_url rec_version license_id item_notes <<< "$row_entry"
    printf "%-32s %-48s %-10s %-14s %s\n" "$kext_name" "$repo_url" "$rec_version" "$license_id" "$item_notes"
  done

  printf "\n=== Self-Built / Patched Kexts in This Repository ===\n\n"
  printf "%-40s %-44s %s\n" "Kext" "Repository Path" "Purpose"
  printf "%-40s %-44s %s\n" "----" "---------------" "-------"
  local custom_entry custom_name custom_path custom_purpose
  for custom_entry in "${CUSTOM_ROWS[@]}"; do
    IFS='|' read -r custom_name custom_path custom_purpose <<< "$custom_entry"
    printf "%-40s %-44s %s\n" "$custom_name" "$custom_path" "$custom_purpose"
  done
}

fetch_github_release_asset() {
  local repo_slug="$1"
  local pattern_regex="$2"
  local dest_dir="$3"
  local api_url="https://api.github.com/repos/${repo_slug}/releases/latest"
  local asset_url
  asset_url="$(curl -fsSL "$api_url" | python3 -c '
import json, re, sys
payload = json.load(sys.stdin)
pattern = re.compile(sys.argv[1])
for asset in payload.get("assets", []):
    asset_name = asset.get("name", "")
    if pattern.search(asset_name):
        print(asset.get("browser_download_url", ""))
        break
' "$pattern_regex")"
  if [[ -z "$asset_url" ]]; then
    printf "Warning: no matching release asset found for %s (%s)\n" "$repo_slug" "$pattern_regex" >&2
    return 1
  fi
  local file_name
  file_name="$(basename "$asset_url")"
  printf "Downloading %s -> %s/%s\n" "$repo_slug" "$dest_dir" "$file_name"
  curl -fSL "$asset_url" -o "${dest_dir}/${file_name}"
}

fetch_all_releases() {
  local output_dir="$1"
  mkdir -p "$output_dir"
  local release_specs=(
    "acidanthera/Lilu|RELEASE\\.zip$"
    "acidanthera/VirtualSMC|RELEASE\\.zip$"
    "acidanthera/AppleALC|RELEASE\\.zip$"
    "acidanthera/BrcmPatchRAM|RELEASE\\.zip$"
    "acidanthera/NVMeFix|RELEASE\\.zip$"
    "acidanthera/RestrictEvents|RELEASE\\.zip$"
    "acidanthera/VoodooPS2|RELEASE\\.zip$"
    "1Revenger1/ECEnabler|RELEASE\\.zip$"
    "VoodooI2C/VoodooI2C|\\.zip$"
    "acidanthera/OpenCorePkg|RELEASE\\.zip$"
  )
  local spec_entry repo_slug asset_regex
  for spec_entry in "${release_specs[@]}"; do
    IFS='|' read -r repo_slug asset_regex <<< "$spec_entry"
    fetch_github_release_asset "$repo_slug" "$asset_regex" "$output_dir" || true
  done
  printf "\nManual items (no standard single-zip GitHub release asset):\n"
  printf "  - AMFIPass.kext: https://github.com/dhinakg/AMFIPass\n"
  printf "  - AppleMCEReporterDisabler.kext: https://github.com/AMD-OSX/AMD_Vanilla\n"
  printf "  - OpenHfsPlus.efi: https://github.com/acidanthera/OcBinaryData/tree/master/Drivers\n"
}

main() {
  local command_mode="${1:---list}"
  case "$command_mode" in
    --list)
      print_catalog
      ;;
    --fetch)
      if [[ $# -lt 2 ]]; then
        print_usage >&2
        exit 1
      fi
      fetch_all_releases "$2"
      ;;
    -h|--help)
      print_usage
      ;;
    *)
      print_usage >&2
      exit 1
      ;;
  esac
}

main "$@"
