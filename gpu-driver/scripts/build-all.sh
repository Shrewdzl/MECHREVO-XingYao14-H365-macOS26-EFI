#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
USERSPACE_DIR="${SCRIPT_DIR}/../userspace"
OUT_ROOT="${BUILD_DIR:-${SCRIPT_DIR}/../build}"
SKIP_NVMTL=0
SKIP_VCN=0

while [ "$#" -gt 0 ]; do
    case "$1" in
        --skip-nvmtl)
            SKIP_NVMTL=1
            shift
            ;;
        --skip-vcn)
            SKIP_VCN=1
            shift
            ;;
        --build-dir)
            OUT_ROOT="$2"
            shift 2
            ;;
        *)
            echo "Usage: $0 [--build-dir DIR] [--skip-nvmtl] [--skip-vcn]" >&2
            exit 2
            ;;
    esac
done

mkdir -p "${OUT_ROOT}"

for component in libvcnvt mesboot phxwake_fast phxhdmi vcn_settle icon_warmup regdump96; do
    echo "== building ${component} =="
    BUILD_DIR="${OUT_ROOT}/${component}" bash "${USERSPACE_DIR}/${component}/build.sh"
done

if [ "${SKIP_VCN}" -eq 0 ]; then
    echo "== building StrixVCNDecoder =="
    BUILD_DIR="${OUT_ROOT}/StrixVCNDecoder" bash "${USERSPACE_DIR}/StrixVCNDecoder/build.sh"
    echo "== building StrixVCNEncoder =="
    BUILD_DIR="${OUT_ROOT}/StrixVCNEncoder" bash "${USERSPACE_DIR}/StrixVCNEncoder/build.sh"
fi

if [ "${SKIP_NVMTL}" -eq 0 ]; then
    echo "== building NVMTLDriver =="
    BUILD_DIR="${OUT_ROOT}/NVMTLDriver" bash "${USERSPACE_DIR}/NVMTLDriver/build.sh"
fi

echo "build-all complete: ${OUT_ROOT}"
