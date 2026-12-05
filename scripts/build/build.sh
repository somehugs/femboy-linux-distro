#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

source "${PROJECT_ROOT}/configs/build.conf"

echo "=================================="
echo "       FEMBOY LINUX BUILD"
echo "=================================="

echo
echo "Distribution: ${DISTRO_NAME}"
echo "Version:      ${DISTRO_VERSION}"
echo "Architecture: ${TARGET_ARCH}"
echo "Target:       ${TARGET_TRIPLET}"
echo "Libc:         ${TARGET_LIBC}"
echo "Init:         ${TARGET_INIT}"
echo "Build jobs:   ${BUILD_JOBS}"

echo
echo "[1/3] Checking architecture..."

if [[ "$(uname -m)" != "${TARGET_ARCH}" ]]; then
    echo "[ERROR] Unsupported host architecture"
    exit 1
fi

echo "[OK] Architecture supported"

echo
echo "[2/3] Creating build directories..."

mkdir -p \
    "${BUILD_DIR}" \
    "${SOURCE_DIR}" \
    "${TOOLCHAIN_DIR}" \
    "${OUTPUT_DIR}" \
    "${ROOTFS_DIR}"

echo "[OK] Directories created"

echo
echo "[3/3] Checking compiler..."

if ! command -v gcc >/dev/null 2>&1; then
    echo "[ERROR] GCC not found"
    exit 1
fi

echo "[OK] GCC: $(gcc --version | head -n 1)"

echo
echo "=================================="
echo " BUILD ENVIRONMENT READY!"
echo "=================================="
