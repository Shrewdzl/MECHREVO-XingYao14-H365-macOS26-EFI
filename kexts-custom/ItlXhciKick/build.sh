#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

SDK_PATH="${SDK_PATH:-$(xcrun --sdk macosx --show-sdk-path)}"
KERNEL_HEADERS="${SDK_PATH}/System/Library/Frameworks/Kernel.framework/Versions/A/Headers"

if [[ ! -d "$KERNEL_HEADERS" ]]; then
  printf "Error: Kernel.framework headers not found under %s\n" "$SDK_PATH" >&2
  printf "Install Xcode or CommandLineTools, or set SDK_PATH explicitly.\n" >&2
  exit 1
fi

COMPILE_FLAGS=(
  -target x86_64-apple-macos15.0
  -DKERNEL -DAPPLE -DNeXT
  -mkernel -nostdinc
  -fno-builtin -fno-common -fno-exceptions -fno-rtti -fapple-kext -mno-sse
  -O2 -Wall -Wextra
  -Wno-unused-parameter -Wno-deprecated-declarations -Wno-inconsistent-missing-override
  "-I${KERNEL_HEADERS}"
)

BUILD_DIR="${SCRIPT_DIR}/build"
BUNDLE_DIR="${BUILD_DIR}/ItlXhciKick.kext"
mkdir -p "$BUILD_DIR"

if [[ -e "$BUNDLE_DIR" ]]; then
  mv "$BUNDLE_DIR" "${HOME}/.Trash/ItlXhciKick.kext.$(date +%s)"
fi

clang++ "${COMPILE_FLAGS[@]}" -c src/ItlXhciKick.cpp -o "${BUILD_DIR}/ItlXhciKick.o"
clang++ "${COMPILE_FLAGS[@]}" -c src/kmod_glue.cpp -o "${BUILD_DIR}/kmod_glue.o"

mkdir -p "${BUNDLE_DIR}/Contents/MacOS"
clang++ -target x86_64-apple-macos15.0 -Wl,-kext -nostdlib -Wl,-undefined,dynamic_lookup \
  "${BUILD_DIR}/ItlXhciKick.o" "${BUILD_DIR}/kmod_glue.o" \
  -o "${BUNDLE_DIR}/Contents/MacOS/ItlXhciKick"

cp Info.plist "${BUNDLE_DIR}/Contents/Info.plist"
plutil -lint "${BUNDLE_DIR}/Contents/Info.plist"
codesign --force --sign - "$BUNDLE_DIR"
printf "Built %s\n" "$BUNDLE_DIR"
