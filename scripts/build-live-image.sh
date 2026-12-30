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
[[ "${BUILD_DIR}" == /* ]] || fail "SCORPIONOS_BUILD_DIR must be an absolute path."
[[ "${BUILD_DIR}" != "/" && "${BUILD_DIR}" != "/var" && "${BUILD_DIR}" != "/var/tmp" ]] || fail "Refusing an unsafe build directory."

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
    --distribution trixie \
    --architectures amd64 \
    --binary-image iso-hybrid \
    --archive-areas main \
    --debian-installer false \
    --apt-recommends false \
    --bootappend-live "boot=live components hostname=scorpionos"

log "Building the prototype ISO. This step requires network access to Debian package mirrors."
lb build

log "Build completed. Candidate ISO files:"
find "${BUILD_DIR}" -maxdepth 1 -type f -name '*.iso' -printf '%p (%s bytes)\n' -print

log "SHA-256 checksums:"
find "${BUILD_DIR}" -maxdepth 1 -type f -name '*.iso' -print0 | sort -z | xargs -0 -r sha256sum
log "Build output remains inside the dedicated build directory. No host block device or USB is accessed."
