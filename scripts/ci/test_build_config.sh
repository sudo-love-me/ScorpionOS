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

# Inject a find failure in the manifest pipeline after layout validation.
# The first five find calls belong to tree/layout validation; call six hashes.
find_calls=0
find() {
    find_calls=$((find_calls + 1))
    if [[ "${find_calls}" -ge 6 ]]; then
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
find_calls=0
find() {
    find_calls=$((find_calls + 1))
    if [[ "${find_calls}" -ge 6 ]]; then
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

printf 'Build configuration integrity tests passed.\n'
