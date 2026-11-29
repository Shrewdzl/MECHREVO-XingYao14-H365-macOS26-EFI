#!/bin/bash
set -euo pipefail

VERIFY_ONLY=0
OUT_DIR="${STRIXARC_HOME:-/Users/Shared/gpu}/fw"
FW_BASE_URL="${FW_BASE_URL:-https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/amdgpu}"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --verify-only)
            VERIFY_ONLY=1
            shift
            ;;
        --base-url)
            FW_BASE_URL="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 [--verify-only] [--base-url URL] [output_dir]"
            exit 0
            ;;
        *)
            OUT_DIR="$1"
            shift
            ;;
    esac
done

FW_MANIFEST=(
    "gc_11_5_0_imu.bin:469add57cafead90ab1953d6039cd8e39bc50dfd78aa5fd78f019ccf66a0af41"
    "gc_11_5_0_me.bin:338019a1fcdab39729e3f492ffc9f5970c2c81b12c8a4f431494ca28cfdadedf"
    "gc_11_5_0_mec.bin:5e022bae6638967d82e2b1077e3024f52bc83b3cb850aa31fba51469c7517c4c"
    "gc_11_5_0_mes1.bin:c0ae823eb2f3801ba4f0115ff79711ed90a21e224a1f6b430b65ff5496f4225f"
    "gc_11_5_0_mes_2.bin:01fc7ba18a4d9d7e44dafc46d8c82a8573639d623e6eef1405b15f110fe3c7ec"
    "gc_11_5_0_pfp.bin:82ccf0265d841351183b011a79422799431f0c11f6d11165d64d7dfe404bda31"
    "gc_11_5_0_rlc.bin:0dc8b6ef5530a4a53938c8baa0d49cd458607d95233237859fa98d44feb3e985"
    "psp_14_0_0_toc.bin:da82e510ba90b3939656ecd2092870e5eef1c1b71ad2a4b776bc9e57bae1f05f"
    "sdma_6_1_0.bin:85f9f3714de68eee74cdf4852d709bc36a5c73a00e943b707bc2ce10d6b7bab4"
    "vcn_4_0_5.bin:0317ff9e75c9feefaf7511913347522fd5e0543654b58ad48cf696e389178560"
)

compute_sha256() {
    shasum -a 256 "$1" | awk '{print $1}'
}

if [ "${VERIFY_ONLY}" -eq 0 ]; then
    mkdir -p "${OUT_DIR}"
fi

fail_cnt=0
pass_cnt=0
for entry in "${FW_MANIFEST[@]}"; do
    fw_name="${entry%%:*}"
    expect_sha="${entry#*:}"
    dst_path="${OUT_DIR}/${fw_name}"
    if [ "${VERIFY_ONLY}" -eq 0 ]; then
        need_fetch=1
        if [ -f "${dst_path}" ] && [ "$(compute_sha256 "${dst_path}")" = "${expect_sha}" ]; then
            need_fetch=0
        fi
        if [ "${need_fetch}" -eq 1 ]; then
            tmp_path="${dst_path}.tmp.$$"
            curl -fsSL --retry 3 "${FW_BASE_URL}/${fw_name}" -o "${tmp_path}"
            got_sha="$(compute_sha256 "${tmp_path}")"
            if [ "${got_sha}" != "${expect_sha}" ]; then
                echo "FAIL ${fw_name}: expected ${expect_sha}, got ${got_sha}" >&2
                mkdir -p "${HOME}/.Trash"
                mv -f "${tmp_path}" "${HOME}/.Trash/${fw_name}.bad.$$" 2>/dev/null || true
                fail_cnt=$((fail_cnt + 1))
                continue
            fi
            mv -f "${tmp_path}" "${dst_path}"
            chmod 644 "${dst_path}"
        fi
    fi
    if [ ! -f "${dst_path}" ]; then
        echo "MISSING ${dst_path}" >&2
        fail_cnt=$((fail_cnt + 1))
        continue
    fi
    actual_sha="$(compute_sha256 "${dst_path}")"
    if [ "${actual_sha}" != "${expect_sha}" ]; then
        echo "MISMATCH ${fw_name}: expected ${expect_sha}, got ${actual_sha}" >&2
        fail_cnt=$((fail_cnt + 1))
    else
        echo "OK ${fw_name} (${actual_sha})"
        pass_cnt=$((pass_cnt + 1))
    fi
done

echo "verified ${pass_cnt}/${#FW_MANIFEST[@]} firmware files in ${OUT_DIR}"
[ "${fail_cnt}" -eq 0 ]
