#!/usr/bin/env bash

set -euo pipefail

echo "🎀 Femboy Linux - Host Environment Check"
echo

if [[ "$(uname -m)" != "x86_64" ]]; then
    echo "[ERROR] Unsupported architecture"
    exit 1
fi

echo "[OK] Architecture: x86_64"

TOOLS=(
    gcc
    g++
    make
    ld
    as
    git
    wget
    curl
    xz
    cpio
    rsync
    python3
)

for tool in "${TOOLS[@]}"; do
    if command -v "$tool" >/dev/null 2>&1; then
        echo "[OK] $tool"
    else
        echo "[MISSING] $tool"
    fi
done

if [[ -e /dev/kvm ]]; then
    echo "[OK] KVM available"
else
    echo "[WARNING] KVM unavailable"
fi

echo
echo "Host environment check completed."
