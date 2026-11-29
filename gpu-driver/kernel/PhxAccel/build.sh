#!/bin/zsh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
COMMON_INC="$(cd "$HERE/../../common/include" && pwd)"
BRINGUP_INC="$(cd "$HERE/../PhxBringup" && pwd)"
SDK="$(/usr/bin/xcrun --show-sdk-path)"
KRNL_INC="$SDK/System/Library/Frameworks/Kernel.framework/Versions/A/Headers"
OUT="$HERE/build/PhxAccel.kext"
mkdir -p "$HERE/build"
mkdir -p "$OUT/Contents/MacOS"

CXXFLAGS=(-arch x86_64 -mmacosx-version-min=11.0 -fapple-kext -mkernel -nostdinc
  -I"$KRNL_INC" -I"$HERE" -I"$COMMON_INC" -I"$BRINGUP_INC"
  -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT
  -std=c++17 -fno-rtti -fno-exceptions -fno-builtin -fno-common -mno-sse -O2
  -Wall -Wno-unused-parameter -Wno-inconsistent-missing-override -Wno-unused-function -Wno-unused-variable -Wno-deprecated-declarations)

/usr/bin/clang++ "${CXXFLAGS[@]}" -I"$HERE/accel" -I"$HERE/accel/iofam" -I"$HERE/accel/re" \
  -DNMX_ACCEL -DNM_TAHOE -DPHX_FB \
  -c "$HERE/accel/nvrm-accel.cpp" -o "$HERE/build/accel.o"
/usr/bin/clang++ "${CXXFLAGS[@]}" \
  -c "$HERE/accel/phxfb.cpp" -o "$HERE/build/phxfb.o"
/usr/bin/clang++ "${CXXFLAGS[@]}" \
  -c "$HERE/accel/phxagdc.cpp" -o "$HERE/build/phxagdc.o"
/usr/bin/clang++ -arch x86_64 -mmacosx-version-min=11.0 -nostdlib -Xlinker -kext -Wl,-undefined,dynamic_lookup \
  "$HERE/build/accel.o" "$HERE/build/phxfb.o" "$HERE/build/phxagdc.o" \
  -o "$OUT/Contents/MacOS/PhxAccel"
cp "$HERE/Info.plist" "$OUT/Contents/Info.plist"
plutil -lint "$OUT/Contents/Info.plist" >/dev/null
codesign --force --sign - "$OUT"
codesign --verify --strict "$OUT"
/usr/bin/dwarfdump --uuid "$OUT/Contents/MacOS/PhxAccel"
/usr/bin/shasum -a 256 "$OUT/Contents/MacOS/PhxAccel"
