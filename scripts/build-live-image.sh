#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

# Avoid inheriting an attacker-controlled PATH in this root-only build script.
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd -P)"
readonly CONFIG_SOURCE="${REPO_ROOT}/config"
readonly DEFAULT_BUILD_DIR="/var/tmp/scorpionos-live-build"
BUILD_DIR="${SCORPIONOS_BUILD_DIR:-${DEFAULT_BUILD_DIR}}"
BUILD_TIMEOUT_SECONDS="${SCORPIONOS_BUILD_TIMEOUT_SECONDS:-14400}"
DEBIAN_SNAPSHOT="${SCORPIONOS_DEBIAN_SNAPSHOT:-}"
SECURITY_SNAPSHOT="${SCORPIONOS_SECURITY_SNAPSHOT:-}"

log() { printf '[scorpionos-live-build] %s\n' "$*"; }
fail() { printf '[scorpionos-live-build] ERROR: %s\n' "$*" >&2; exit 1; }

on_error() {
    local exit_code=$?
    if [[ "${exit_code}" -eq 124 ]]; then
        printf '[scorpionos-live-build] ERROR: build timed out; preserve the build directory and logs for review.\n' >&2
    else
        printf '[scorpionos-live-build] ERROR: command failed at line %s (exit %s).\n' "${BASH_LINENO[0]:-unknown}" "${exit_code}" >&2
    fi
    exit "${exit_code}"
}
trap on_error ERR

[[ "$(id -u)" -eq 0 ]] || fail "Run this script as root inside the disposable Debian build VM."
[[ -r /etc/os-release ]] || fail "Cannot identify the build operating system."
# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "debian" && "${VERSION_CODENAME:-}" == "trixie" ]] || fail "Only Debian 13 (Trixie) is permitted for this prototype."
[[ "$(dpkg --print-architecture)" == "amd64" ]] || fail "Only amd64 is permitted for this prototype."
command -v find >/dev/null 2>&1 || fail "find is required to verify the privileged source checkout."
command -v stat >/dev/null 2>&1 || fail "stat is required to verify the privileged source checkout."

# This script sources helpers from the checkout and later passes its config to
# privileged live-build. A user-owned checkout could be changed concurrently
# after validation, so require the complete checkout to be root-owned and not
# group/world-writable before sourcing any repository-controlled helper.
[[ "$(stat --format='%u' -- "${REPO_ROOT}")" == "0" ]] || fail "Privileged builds require a root-owned source checkout; create a trusted root-owned clone of the reviewed commit."
UNTRUSTED_SOURCE_ENTRY="$(find "${REPO_ROOT}" ! -uid 0 -print -quit)" || fail "Could not verify source checkout ownership."
[[ -z "${UNTRUSTED_SOURCE_ENTRY}" ]] || fail "Source checkout contains a non-root-owned entry; refusing to source repository-controlled code as root."
WRITABLE_SOURCE_ENTRY="$(find "${REPO_ROOT}" -perm /022 -print -quit)" || fail "Could not verify source checkout permissions."
[[ -z "${WRITABLE_SOURCE_ENTRY}" ]] || fail "Source checkout contains a group/world-writable entry; refusing privileged build."

[[ -r "${SCRIPT_DIR}/lib/snapshot-inputs.sh" && ! -L "${SCRIPT_DIR}/lib/snapshot-inputs.sh" ]] || fail "Snapshot input validator is missing or unsafe."
# shellcheck source=scripts/lib/snapshot-inputs.sh
. "${SCRIPT_DIR}/lib/snapshot-inputs.sh"
[[ -n "${DEBIAN_SNAPSHOT}" ]] || fail "Set SCORPIONOS_DEBIAN_SNAPSHOT to a verified immutable Debian snapshot timestamp."
[[ -n "${SECURITY_SNAPSHOT}" ]] || fail "Set SCORPIONOS_SECURITY_SNAPSHOT to a verified immutable Debian Security snapshot timestamp."
scorpionos_validate_snapshot_timestamp "${DEBIAN_SNAPSHOT}" || fail "SCORPIONOS_DEBIAN_SNAPSHOT must be a valid past UTC timestamp in YYYYMMDDTHHMMSSZ format."
scorpionos_validate_snapshot_timestamp "${SECURITY_SNAPSHOT}" || fail "SCORPIONOS_SECURITY_SNAPSHOT must be a valid past UTC timestamp in YYYYMMDDTHHMMSSZ format."
DEBIAN_SNAPSHOT_URL="https://snapshot.debian.org/archive/debian/${DEBIAN_SNAPSHOT}/"
SECURITY_SNAPSHOT_URL="https://snapshot.debian.org/archive/debian-security/${SECURITY_SNAPSHOT}/"
command -v lb >/dev/null 2>&1 || fail "live-build is missing. Install it from the configured Debian 13 main archive."
command -v timeout >/dev/null 2>&1 || fail "GNU timeout is required to bound the build duration."
command -v git >/dev/null 2>&1 || fail "git is required to record the exact source commit."
command -v stat >/dev/null 2>&1 || fail "stat is required to inspect repository ownership."
command -v dpkg-query >/dev/null 2>&1 || fail "dpkg-query is required to record package versions."
ARCHIVE_KEYRING_VERSION="$(dpkg-query -W -f='${Version}' debian-archive-keyring 2>/dev/null)" || fail "debian-archive-keyring must be installed to verify Debian repository signatures."
[[ -r "${SCRIPT_DIR}/lib/build-config.sh" && ! -L "${SCRIPT_DIR}/lib/build-config.sh" ]] || fail "Build configuration validator is missing or unsafe."
# shellcheck source=scripts/lib/build-config.sh
. "${SCRIPT_DIR}/lib/build-config.sh"
scorpionos_validate_build_config_layout "${CONFIG_SOURCE}" || fail "Build configuration must contain only safe package-lists/*.list.chroot inputs; custom archives, hooks, auto scripts, stage overrides, links, special files, and writable paths are forbidden."
[[ "${BUILD_DIR}" =~ ^/var/tmp/scorpionos-live-build([.-][A-Za-z0-9._-]+)?$ ]] || fail "Build directory must be /var/tmp/scorpionos-live-build or a named sibling below /var/tmp."
[[ ! -L "${BUILD_DIR}" ]] || fail "Refusing to use a symbolic-link build directory."
[[ "${BUILD_TIMEOUT_SECONDS}" =~ ^[1-9][0-9]{0,4}$ ]] || fail "SCORPIONOS_BUILD_TIMEOUT_SECONDS must be an integer from 1 to 86400."
(( BUILD_TIMEOUT_SECONDS <= 86400 )) || fail "Build timeout must not exceed 86400 seconds."

GIT_COMMAND=(git -C "${REPO_ROOT}")
SOURCE_COMMIT="$("${GIT_COMMAND[@]}" rev-parse --verify HEAD)" || fail "Cannot determine the source commit."
SOURCE_STATUS="$("${GIT_COMMAND[@]}" status --porcelain --untracked-files=all)" || fail "Cannot inspect source checkout status."
[[ -z "${SOURCE_STATUS}" ]] || fail "Source checkout is not clean; commit or remove local changes before building."

if [[ -e "${BUILD_DIR}" ]]; then
    [[ -d "${BUILD_DIR}" ]] || fail "Build path exists and is not a directory: ${BUILD_DIR}"
    [[ -z "$(find "${BUILD_DIR}" -mindepth 1 -maxdepth 1 -print -quit)" ]] || fail "Build directory is not empty; refusing to overwrite existing data: ${BUILD_DIR}"
else
    install -d -m 0750 -- "${BUILD_DIR}"
fi
[[ "$(stat --format='%u' -- "${BUILD_DIR}")" -eq 0 ]] || fail "Build directory must be owned by root; refusing a user-controlled directory."
chmod 0750 -- "${BUILD_DIR}"

readonly BUILD_LOG="${BUILD_DIR}/build.log"
readonly BUILD_METADATA="${BUILD_DIR}/build-metadata.txt"
readonly CONFIG_MANIFEST="${BUILD_DIR}/build-config-sha256.txt"
: > "${BUILD_LOG}"
chmod 0600 -- "${BUILD_LOG}"

run_logged() {
    local description="$1"
    shift
    log "${description}"
    "$@" 2>&1 | tee -a "${BUILD_LOG}"
}

log "Build directory: ${BUILD_DIR}"
log "Recording source and toolchain metadata."
{
    printf 'source_commit=%s\n' "${SOURCE_COMMIT}"
    printf 'build_started_utc=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'distribution=%s\n' "${PRETTY_NAME:-Debian Trixie}"
    printf 'architecture=%s\n' "$(dpkg --print-architecture)"
    printf 'live_build_version=%s\n' "$(dpkg-query -W -f='${Version}' live-build)"
    printf 'debian_archive_keyring_version=%s\n' "${ARCHIVE_KEYRING_VERSION}"
    printf 'build_timeout_seconds=%s\n' "${BUILD_TIMEOUT_SECONDS}"
    printf 'debian_snapshot_timestamp=%s\n' "${DEBIAN_SNAPSHOT}"
    printf 'debian_snapshot_url=%s\n' "${DEBIAN_SNAPSHOT_URL}"
    printf 'security_snapshot_timestamp=%s\n' "${SECURITY_SNAPSHOT}"
    printf 'security_snapshot_url=%s\n' "${SECURITY_SNAPSHOT_URL}"
} > "${BUILD_METADATA}"
chmod 0600 -- "${BUILD_METADATA}"
[[ ! -e "${CONFIG_MANIFEST}" && ! -L "${CONFIG_MANIFEST}" ]] || fail "Refusing to overwrite an unexpected build configuration manifest."
scorpionos_write_build_config_manifest "${CONFIG_SOURCE}" "${CONFIG_MANIFEST}" || fail "Could not create a safe, non-empty build configuration manifest."
chmod 0600 -- "${CONFIG_MANIFEST}"
echo "build_config_sha256_file=${CONFIG_MANIFEST}" >> "${BUILD_METADATA}"
cat "${BUILD_METADATA}" | tee -a "${BUILD_LOG}"
cat "${CONFIG_MANIFEST}" | tee -a "${BUILD_LOG}"

log "Copying the reviewed live-build configuration."
cp -a -- "${CONFIG_SOURCE}" "${BUILD_DIR}/config"
# The source checkout is user-owned. Remove its owner's ability to mutate the
# privileged build copy after validation, then verify ownership and contents.
chown -R --no-dereference 0:0 -- "${BUILD_DIR}/config" || fail "Could not transfer the copied build configuration to root ownership."
CONFIG_NONROOT_ENTRY="$(find "${BUILD_DIR}/config" ! -user 0 -print -quit)" || fail "Could not verify copied build configuration ownership."
[[ -z "${CONFIG_NONROOT_ENTRY}" ]] || fail "Copied build configuration contains a non-root-owned entry."
scorpionos_verify_build_config_manifest "${BUILD_DIR}/config" "${CONFIG_MANIFEST}" || fail "Copied build configuration differs from the validated source manifest or is unsafe; refusing privileged live-build execution."
cd -- "${BUILD_DIR}"

run_logged "Generating Debian 13 amd64 live-build configuration." lb config \
    --ignore-system-defaults \
    --mode debian \
    --system live \
    --distribution trixie \
    --architecture amd64 \
    --binary-image iso-hybrid \
    --archive-areas main \
    --mirror-bootstrap "${DEBIAN_SNAPSHOT_URL}" \
    --mirror-chroot "${DEBIAN_SNAPSHOT_URL}" \
    --mirror-chroot-security "${SECURITY_SNAPSHOT_URL}" \
    --mirror-binary "https://deb.debian.org/debian/" \
    --mirror-binary-security "https://security.debian.org/debian-security/" \
    --apt-options "--yes -oAcquire::Check-Valid-Until=false" \
    --apt-secure true \
    --security true \
    --updates true \
    --firmware-binary false \
    --firmware-chroot false \
    --debian-installer none \
    --apt-recommends false \
    --bootappend-live "boot=live components hostname=scorpionos"

log "Building the prototype ISO with a ${BUILD_TIMEOUT_SECONDS}-second timeout."
run_logged "live-build output:" timeout --signal=TERM --kill-after=60s "${BUILD_TIMEOUT_SECONDS}s" lb build

# Audit the effective APT source configuration retained in the built chroot.
[[ -r "${SCRIPT_DIR}/lib/apt-source-audit.sh" && ! -L "${SCRIPT_DIR}/lib/apt-source-audit.sh" ]] || fail "APT source audit helper is missing or unsafe."
# shellcheck source=scripts/lib/apt-source-audit.sh
. "${SCRIPT_DIR}/lib/apt-source-audit.sh"
scorpionos_audit_apt_sources "${BUILD_DIR}/chroot/etc/apt" "${DEBIAN_SNAPSHOT_URL}" "${SECURITY_SNAPSHOT_URL}" | tee -a "${BUILD_LOG}" || fail "Effective chroot APT sources do not match the two requested immutable Debian snapshots."

# Preserve the signed repository metadata that APT used for this build.
shopt -s nullglob
readonly APT_LIST_DIR="${BUILD_DIR}/chroot/var/lib/apt/lists"
readonly RELEASE_HASHES="${BUILD_DIR}/release-metadata-sha256.txt"
[[ -d "${APT_LIST_DIR}" && ! -L "${APT_LIST_DIR}" ]] || fail "APT package-list directory is missing after the build."
[[ ! -e "${RELEASE_HASHES}" && ! -L "${RELEASE_HASHES}" ]] || fail "Refusing to overwrite an unexpected Release metadata hash file."
debian_inrelease=( "${APT_LIST_DIR}"/snapshot.debian.org_archive_debian_"${DEBIAN_SNAPSHOT}"_*_InRelease )
security_inrelease=( "${APT_LIST_DIR}"/snapshot.debian.org_archive_debian-security_"${SECURITY_SNAPSHOT}"_*_InRelease )
(( ${#debian_inrelease[@]} > 0 )) || fail "No signed Debian InRelease metadata was retained for the requested snapshot."
(( ${#security_inrelease[@]} > 0 )) || fail "No signed Debian Security InRelease metadata was retained for the requested snapshot."
for release_file in "${debian_inrelease[@]}" "${security_inrelease[@]}"; do
    [[ -f "${release_file}" && ! -L "${release_file}" && -s "${release_file}" ]] || fail "Unexpected or empty APT Release metadata file: ${release_file}"
done
sha256sum -- "${debian_inrelease[@]}" "${security_inrelease[@]}" > "${RELEASE_HASHES}"
chmod 0600 -- "${RELEASE_HASHES}"
cat "${RELEASE_HASHES}" | tee -a "${BUILD_LOG}"
printf 'release_metadata_sha256_file=%s\n' "${RELEASE_HASHES}" >> "${BUILD_METADATA}"

readonly PACKAGE_MANIFEST="${BUILD_DIR}/binary/live/filesystem.packages"
[[ -s "${PACKAGE_MANIFEST}" && -f "${PACKAGE_MANIFEST}" && ! -L "${PACKAGE_MANIFEST}" ]] || fail "live-build completed without the expected non-empty package manifest: ${PACKAGE_MANIFEST}"
[[ ! -e "${BUILD_DIR}/package-manifest.txt" && ! -L "${BUILD_DIR}/package-manifest.txt" ]] || fail "Refusing to overwrite an unexpected package-manifest destination."
install -m 0600 -- "${PACKAGE_MANIFEST}" "${BUILD_DIR}/package-manifest.txt"
log "Package manifest copied to ${BUILD_DIR}/package-manifest.txt"

readonly DPKG_ADMIN_DIR="${BUILD_DIR}/chroot/var/lib/dpkg"
[[ -d "${DPKG_ADMIN_DIR}" && ! -L "${DPKG_ADMIN_DIR}" ]] || fail "live-build completed without a regular dpkg administrative directory."
[[ -s "${DPKG_ADMIN_DIR}/status" && -f "${DPKG_ADMIN_DIR}/status" && ! -L "${DPKG_ADMIN_DIR}/status" ]] || fail "live-build completed without a regular dpkg status database."
[[ ! -e "${BUILD_DIR}/package-versions.tsv" && ! -L "${BUILD_DIR}/package-versions.tsv" ]] || fail "Refusing to overwrite an unexpected package-version inventory destination."
LC_ALL=C dpkg-query --admindir="${DPKG_ADMIN_DIR}" --show --showformat='${binary:Package}\t${Version}\t${db:Status-Abbrev}\n' | LC_ALL=C sort > "${BUILD_DIR}/package-versions.tsv"
[[ -s "${BUILD_DIR}/package-versions.tsv" ]] || fail "Package version inventory is empty."
chmod 0600 -- "${BUILD_DIR}/package-versions.tsv"
log "Installed package/version inventory saved to ${BUILD_DIR}/package-versions.tsv"

shopt -s nullglob
iso_files=("${BUILD_DIR}"/*.iso)
(( ${#iso_files[@]} > 0 )) || fail "live-build returned success but produced no ISO artifact."

log "Build completed. Candidate ISO files:"
for iso_file in "${iso_files[@]}"; do
    [[ -f "${iso_file}" && ! -L "${iso_file}" ]] || fail "Refusing an unexpected ISO artifact path: ${iso_file}"
    [[ -s "${iso_file}" ]] || fail "ISO artifact is empty: ${iso_file}"
    printf '[scorpionos-live-build] %s (%s bytes)\n' "${iso_file}" "$(stat --format='%s' -- "${iso_file}")"
done

log "SHA-256 checksums:"
sha256sum -- "${iso_files[@]}" | tee -a "${BUILD_LOG}"
printf 'build_completed_utc=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "${BUILD_METADATA}"
log "Logs, metadata, package manifest, and ISO remain inside the dedicated build directory."
log "No host block device or USB is accessed."
