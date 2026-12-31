#!/usr/bin/env bash
set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd -P)"
readonly CONFIG_SOURCE="${REPO_ROOT}/config"
readonly DEFAULT_BUILD_DIR="/var/tmp/scorpionos-live-build"
BUILD_DIR="${SCORPIONOS_BUILD_DIR:-${DEFAULT_BUILD_DIR}}"

log() { printf '[scorpionos-live-build] %s\n' "$*"; }
fail() { printf '[scorpionos-live-build] ERROR: %s\n' "$*" >&2; exit 1; }

on_error() {
    local exit_code=$?
    printf '[scorpionos-live-build] ERROR: command failed at line %s (exit %s).\n' "${BASH_LINENO[0]:-unknown}" "${exit_code}" >&2
    exit "$exit_code"
}
trap on_error ERR

[[ "$(id -u)" -eq 0 ]] || fail "Run this script as root inside the disposable Debian build VM."
[[ -r /etc/os-release ]] || fail "Cannot identify the build operating system."
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "debian" && "${VERSION_CODENAME:-}" == "trixie" ]] || fail "Only Debian 13 (Trixie) is permitted for this prototype."
[[ "$(dpkg --print-architecture)" == "amd64" ]] || fail "Only amd64 is permitted for this prototype."
command -v lb >/dev/null 2>&1 || fail "live-build is missing. Install it from the configured Debian 13 main archive."
[[ -d "${CONFIG_SOURCE}" ]] || fail "Repository config directory is missing: ${CONFIG_SOURCE}"
[[ "${BUILD_DIR}" =~ ^/var/tmp/scorpionos-live-build([.-][A-Za-z0-9._-]+)?$ ]] || fail "Build directory must be /var/tmp/scorpionos-live-build or a named sibling below /var/tmp."
[[ ! -L "${BUILD_DIR}" ]] || fail "Refusing to use a symbolic-link build directory."

if [[ -e "${BUILD_DIR}" ]]; then
    [[ -d "${BUILD_DIR}" ]] || fail "Build path exists and is not a directory: ${BUILD_DIR}"
    [[ -z "$(find "${BUILD_DIR}" -mindepth 1 -maxdepth 1 -print -quit)" ]] || fail "Build directory is not empty; refusing to overwrite existing data: ${BUILD_DIR}"
else
    install -d -m 0750 -- "${BUILD_DIR}"
fi

log "Build directory: ${BUILD_DIR}"
log "Copying the reviewed live-build configuration."
cp -a -- "${CONFIG_SOURCE}" "${BUILD_DIR}/config"
cd -- "${BUILD_DIR}"

log "Generating Debian 13 amd64 live-build configuration."
lb config \
    --ignore-system-defaults \
    --mode debian \
    --system live \
    --distribution trixie \
    --architecture amd64 \
    --binary-image iso-hybrid \
    --archive-areas main \
    --security true \
    --updates true \
    --firmware-binary false \
    --firmware-chroot false \
    --debian-installer none \
    --apt-recommends false \
    --bootappend-live "boot=live components hostname=scorpionos"

log "Building the prototype ISO. This step requires network access to Debian package mirrors."
lb build

shopt -s nullglob
iso_files=("${BUILD_DIR}"/*.iso)
(( ${#iso_files[@]} > 0 )) || fail "live-build returned success but produced no ISO artifact."

log "Build completed. Candidate ISO files:"
for iso_file in "${iso_files[@]}"; do
    [[ -f "${iso_file}" && ! -L "${iso_file}" ]] || fail "Refusing an unexpected ISO artifact path: ${iso_file}"
    printf '[scorpionos-live-build] %s (%s bytes)\\n' "${iso_file}" "$(stat --format='%s' -- "${iso_file}")"
done

log "SHA-256 checksums:"
sha256sum -- "${iso_files[@]}"
log "Build output remains inside the dedicated build directory. No host block device or USB is accessed."
