#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=../lib/build-config.sh
. "${SCRIPT_DIR}/../lib/build-config.sh"

TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "${TEST_ROOT}"' EXIT
SOURCE="${TEST_ROOT}/source"
COPY="${TEST_ROOT}/copy"
MANIFEST="${TEST_ROOT}/manifest.sha256"

fail() {
    printf 'Build configuration test failed: %s\n' "$*" >&2
    exit 1
}

mkdir -m 0700 -- "${SOURCE}"
mkdir -m 0700 -- "${SOURCE}/package-lists"
printf 'curl\nca-certificates\n' > "${SOURCE}/package-lists/base.list.chroot"
chmod 0600 -- "${SOURCE}/package-lists/base.list.chroot"

scorpionos_validate_build_config_tree "${SOURCE}" || fail "safe configuration tree rejected"
scorpionos_validate_build_config_layout "${SOURCE}" || fail "safe package-list-only configuration layout rejected"
scorpionos_write_build_config_manifest "${SOURCE}" "${MANIFEST}" || fail "manifest creation failed"
cp -a -- "${SOURCE}" "${COPY}"
scorpionos_verify_build_config_manifest "${COPY}" "${MANIFEST}" || fail "unchanged copy did not match manifest"

printf 'modified\n' >> "${COPY}/package-lists/base.list.chroot"
if scorpionos_verify_build_config_manifest "${COPY}" "${MANIFEST}"; then
    fail "modified copied file matched original manifest"
fi
rm -rf -- "${COPY}"
cp -a -- "${SOURCE}" "${COPY}"

ln -s -- base.list.chroot "${SOURCE}/package-lists/link"
if scorpionos_validate_build_config_tree "${SOURCE}"; then
    fail "symbolic link was accepted"
fi
rm -- "${SOURCE}/package-lists/link"

mkfifo -- "${SOURCE}/package-lists/special"
if scorpionos_validate_build_config_tree "${SOURCE}"; then
    fail "special file was accepted"
fi
rm -- "${SOURCE}/package-lists/special"

chmod 0770 -- "${SOURCE}/package-lists"
if scorpionos_validate_build_config_tree "${SOURCE}"; then
    fail "group/world-writable directory was accepted"
fi
chmod 0700 -- "${SOURCE}/package-lists"

chmod 0660 -- "${SOURCE}/package-lists/base.list.chroot"
if scorpionos_validate_build_config_tree "${SOURCE}"; then
    fail "group/world-writable file was accepted"
fi
chmod 0600 -- "${SOURCE}/package-lists/base.list.chroot"

mkdir -m 0700 -- "${SOURCE}/archives"
if scorpionos_validate_build_config_layout "${SOURCE}"; then
    fail "custom APT archives directory was accepted"
fi
rmdir -- "${SOURCE}/archives"

mkdir -m 0700 -- "${SOURCE}/auto"
if scorpionos_validate_build_config_layout "${SOURCE}"; then
    fail "live-build auto configuration directory was accepted"
fi
rmdir -- "${SOURCE}/auto"

# A failed filesystem traversal must not be interpreted as an empty safe tree.
find() {
    return 1
}
if scorpionos_validate_build_config_tree "${SOURCE}"; then
    fail "configuration tree accepted after find traversal failure"
fi
if scorpionos_validate_build_config_layout "${SOURCE}"; then
    fail "configuration layout accepted after find traversal failure"
fi
unset -f find

# Inject failure only for the manifest pipeline's relative-tree traversal.
# Layout validation uses the absolute configuration directory as its find root.
find() {
    if [[ "${1:-}" == "." ]]; then
        return 1
    fi
    command find "$@"
}
FAILED_MANIFEST="${TEST_ROOT}/failed-manifest.sha256"
if scorpionos_write_build_config_manifest "${SOURCE}" "${FAILED_MANIFEST}"; then
    fail "manifest writer accepted a failed find pipeline"
fi
[[ ! -e "${FAILED_MANIFEST}" && ! -L "${FAILED_MANIFEST}" ]] || fail "failed manifest pipeline left a published manifest"
unset -f find

# Verification must also reject a failed hash pipeline and clean its temporary file.
find() {
    if [[ "${1:-}" == "." ]]; then
        return 1
    fi
    command find "$@"
}
if scorpionos_verify_build_config_manifest "${COPY}" "${MANIFEST}"; then
    fail "manifest verifier accepted a failed find pipeline"
fi
unset -f find
for temporary_file in "${MANIFEST}".verify.*; do
    [[ ! -e "${temporary_file}" ]] || fail "manifest verification left a temporary file"
done

# A failed downstream pipeline stage must not publish a partial manifest.
for failed_command in sort xargs; do
    if [[ "${failed_command}" == "sort" ]]; then
        sort() { return 1; }
    else
        xargs() { return 1; }
    fi
    FAILED_STAGE_MANIFEST="${TEST_ROOT}/failed-${failed_command}.sha256"
    if scorpionos_write_build_config_manifest "${SOURCE}" "${FAILED_STAGE_MANIFEST}"; then
        fail "manifest writer accepted failed ${failed_command} stage"
    fi
    [[ ! -e "${FAILED_STAGE_MANIFEST}" && ! -L "${FAILED_STAGE_MANIFEST}" ]] || fail "failed ${failed_command} stage published a partial manifest"
    unset -f "${failed_command}"
done

# Existing destinations must never be replaced, including under a race.
EXISTING_MANIFEST="${TEST_ROOT}/existing-manifest.sha256"
printf 'owner-controlled sentinel\n' > "${EXISTING_MANIFEST}"
if scorpionos_write_build_config_manifest "${SOURCE}" "${EXISTING_MANIFEST}"; then
    fail "manifest writer replaced an existing destination"
fi
[[ "$(cat -- "${EXISTING_MANIFEST}")" == "owner-controlled sentinel" ]] || fail "existing manifest content was changed"

# Manifest tampering must be detected, and the verification temp file removed.
TAMPERED_MANIFEST="${TEST_ROOT}/tampered-manifest.sha256"
cp -- "${MANIFEST}" "${TAMPERED_MANIFEST}"
printf '# tampered\n' >> "${TAMPERED_MANIFEST}"
if scorpionos_verify_build_config_manifest "${COPY}" "${TAMPERED_MANIFEST}"; then
    fail "tampered manifest was accepted"
fi
for temporary_file in "${TAMPERED_MANIFEST}".verify.*; do
    [[ ! -e "${temporary_file}" ]] || fail "tampered-manifest verification left a temporary file"
done

printf 'Build configuration integrity tests passed.\n'
