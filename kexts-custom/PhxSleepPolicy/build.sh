#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MACKERNELSDK="${MACKERNELSDK:-${SCRIPT_DIR}/MacKernelSDK}"
BUILD_DIR="${SCRIPT_DIR}/build"
BUNDLE_DIR="${BUILD_DIR}/PhxSleepPolicy.kext"

if [[ ! -d "${MACKERNELSDK}/Headers" || ! -d "${MACKERNELSDK}/Library/x86_64" ]]; then
  printf "Error: MacKernelSDK not found at %s\n" "$MACKERNELSDK" >&2
  printf "Clone https://github.com/acidanthera/MacKernelSDK and set MACKERNELSDK=/path/to/MacKernelSDK\n" >&2
  exit 1
fi

if [[ -d "$BUILD_DIR" ]]; then
  mv "$BUILD_DIR" "${HOME}/.Trash/phxsleep_build_$$_$(date +%s)"
fi

mkdir -p "${BUNDLE_DIR}/Contents/MacOS"

clang++ -arch x86_64 -mmacosx-version-min=11.0 -fapple-kext -mkernel -nostdinc \
  -I"${MACKERNELSDK}/Headers" \
  -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT \
  -std=c++17 -fno-rtti -fno-exceptions -fno-builtin -fno-common -mno-sse -O2 \
  -Wall -Wextra -Wno-unused-parameter -Wno-inconsistent-missing-override \
  -c "${SCRIPT_DIR}/PhxSleepPolicy.cpp" -o "${BUILD_DIR}/PhxSleepPolicy.o"

clang -arch x86_64 -mmacosx-version-min=11.0 -mkernel -nostdinc \
  -I"${MACKERNELSDK}/Headers" -DKERNEL -DKERNEL_PRIVATE -mno-sse -O2 \
  -c "${SCRIPT_DIR}/info.c" -o "${BUILD_DIR}/info.o"

clang++ -arch x86_64 -mmacosx-version-min=11.0 -nostdlib -Xlinker -kext \
  -L"${MACKERNELSDK}/Library/x86_64" -lkmodc++ -lkmod -lcc_kext \
  "${BUILD_DIR}/PhxSleepPolicy.o" "${BUILD_DIR}/info.o" \
  -o "${BUNDLE_DIR}/Contents/MacOS/PhxSleepPolicy"

cp "${SCRIPT_DIR}/Info.plist" "${BUNDLE_DIR}/Contents/Info.plist"
plutil -lint "${BUNDLE_DIR}/Contents/Info.plist" >/dev/null
codesign --force --sign - "$BUNDLE_DIR"
codesign --verify --strict "$BUNDLE_DIR"
dwarfdump --uuid "${BUNDLE_DIR}/Contents/MacOS/PhxSleepPolicy"
shasum -a 256 "${BUNDLE_DIR}/Contents/MacOS/PhxSleepPolicy"
