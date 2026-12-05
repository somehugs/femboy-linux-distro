#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

MANIFEST="${PROJECT_ROOT}/configs/sources.tsv"
DOWNLOAD_DIR="${PROJECT_ROOT}/sources/downloads"

mkdir -p "${DOWNLOAD_DIR}"

if [[ ! -f "${MANIFEST}" ]]; then
    echo "[ERROR] Source manifest not found: ${MANIFEST}"
    exit 1
fi

for tool in curl sha256sum; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        echo "[ERROR] Missing required tool: ${tool}"
        exit 1
    fi
done

echo "=================================="
echo "     FEMBOY LINUX SOURCE MANAGER"
echo "=================================="

count=0

while IFS= read -r line || [[ -n "${line}" ]]; do

    # Ignore empty lines and comments
    [[ -z "${line//[[:space:]]/}" ]] && continue
    [[ "${line}" == \#* ]] && continue

    IFS=$'\t' read -r name version url sha256 extra <<< "${line}"

    # Validate manifest fields
    if [[ -z "${name:-}" || -z "${version:-}" ||
          -z "${url:-}" || -z "${sha256:-}" || -n "${extra:-}" ]]; then
        echo "[ERROR] Invalid manifest entry:"
        echo "${line}"
        exit 1
    fi

    if [[ ! "${name}" =~ ^[A-Za-z0-9._+-]+$ ||
          ! "${version}" =~ ^[A-Za-z0-9._+-]+$ ]]; then
        echo "[ERROR] Invalid package name or version"
        exit 1
    fi

    if [[ ! "${url}" =~ ^https:// ]]; then
        echo "[ERROR] Only HTTPS URLs are allowed"
        exit 1
    fi

    if [[ ! "${sha256}" =~ ^[[:xdigit:]]{64}$ ]]; then
        echo "[ERROR] Invalid SHA256 for ${name}"
        exit 1
    fi

    archive_name="$(basename "${url%%\?*}")"

    if [[ ! "${archive_name}" =~ ^[A-Za-z0-9._+-]+$ ]]; then
        echo "[ERROR] Invalid archive filename"
        exit 1
    fi

    archive="${DOWNLOAD_DIR}/${archive_name}"

    echo
    echo "[SOURCE] ${name} ${version}"

    # Check whether the archive already exists
    if [[ -f "${archive}" ]]; then
        if printf '%s  %s\n' "${sha256}" "${archive}" |
            sha256sum --check --status; then

            echo "[OK] Archive already downloaded and verified"
            ((count+=1))
            continue
        fi

        echo "[WARNING] Existing archive has invalid checksum"
        rm -f "${archive}"
    fi

    # Download to a temporary file
    temporary="$(mktemp "${archive}.part.XXXXXX")"

    echo "[DOWNLOAD] ${url}"

    if ! curl \
        --fail \
        --location \
        --retry 3 \
        --output "${temporary}" \
        "${url}"; then

        rm -f "${temporary}"
        echo "[ERROR] Download failed"
        exit 1
    fi

    # Verify SHA256
    echo "[VERIFY] Checking SHA256..."

    if ! printf '%s  %s\n' "${sha256}" "${temporary}" |
        sha256sum --check --status; then

        rm -f "${temporary}"
        echo "[ERROR] SHA256 verification failed!"
        exit 1
    fi

    mv "${temporary}" "${archive}"

    echo "[OK] Download verified: ${archive_name}"

    ((count+=1))

done < "${MANIFEST}"

echo
echo "=================================="
echo "Source Manager finished."
echo "Verified archives: ${count}"
echo "=================================="
