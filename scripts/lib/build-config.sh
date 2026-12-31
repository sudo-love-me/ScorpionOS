#!/usr/bin/env bash
# Validate and fingerprint live-build configuration trees before privileged use.

scorpionos_validate_build_config_tree() {
    if [[ "$#" -ne 1 ]]; then
        return 1
    fi

    local config_dir="$1"
    [[ -d "${config_dir}" && ! -L "${config_dir}" ]] || return 1

    # Reject links and every non-regular, non-directory object.
    [[ -z "$(find "${config_dir}" -mindepth 1 ! -type d ! -type f -print -quit)" ]] || return 1

    # Check directories as well as files: writable directories can replace
    # entries after validation even when the files themselves are read-only.
    [[ -z "$(find "${config_dir}" -perm /022 -print -quit)" ]] || return 1
}

scorpionos_write_build_config_manifest() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local manifest="$2"
    scorpionos_validate_build_config_tree "${config_dir}" || return 1
    [[ ! -e "${manifest}" && ! -L "${manifest}" ]] || return 1

    (
        cd -- "${config_dir}" || exit 1
        find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
    ) > "${manifest}"
    [[ -s "${manifest}" ]]
}

scorpionos_verify_build_config_manifest() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local manifest="$2"
    scorpionos_validate_build_config_tree "${config_dir}" || return 1
    [[ -f "${manifest}" && ! -L "${manifest}" && -s "${manifest}" ]] || return 1

    cmp -s -- "${manifest}" <(
        cd -- "${config_dir}" || exit 1
        find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
    )
}
