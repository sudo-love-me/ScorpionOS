#!/usr/bin/env bash
# Validate and fingerprint live-build configuration trees before privileged use.

# Capture the first matching path without hiding find failures in command substitution.
scorpionos_find_first() {
    if [[ "$#" -lt 2 ]]; then
        return 1
    fi

    local output_name="$1"
    shift
    local result
    result="$(find "$@")" || return 1
    printf -v "${output_name}" '%s' "${result}"
}

scorpionos_validate_build_config_tree() {
    if [[ "$#" -ne 1 ]]; then
        return 1
    fi

    local config_dir="$1"
    [[ -d "${config_dir}" && ! -L "${config_dir}" ]] || return 1

    # Reject links and every non-regular, non-directory object.
    local unexpected_entry
    scorpionos_find_first unexpected_entry "${config_dir}" -mindepth 1 ! -type d ! -type f -print -quit || return 1
    [[ -z "${unexpected_entry}" ]] || return 1

    # Check directories as well as files: writable directories can replace
    # entries after validation even when the files themselves are read-only.
    scorpionos_find_first unexpected_entry "${config_dir}" -perm /022 -print -quit || return 1
    [[ -z "${unexpected_entry}" ]]
}

scorpionos_validate_build_config_layout() {
    if [[ "$#" -ne 1 ]]; then
        return 1
    fi

    local config_dir="$1"
    scorpionos_validate_build_config_tree "${config_dir}" || return 1

    # Only package lists are permitted in this prototype. This prevents
    # archives, auto scripts, hooks, or stage overrides from adding sources.
    [[ -d "${config_dir}/package-lists" && ! -L "${config_dir}/package-lists" ]] || return 1
    local unexpected_entry
    scorpionos_find_first unexpected_entry "${config_dir}" -mindepth 1 -maxdepth 1 ! -name package-lists -print -quit || return 1
    [[ -z "${unexpected_entry}" ]] || return 1
    scorpionos_find_first unexpected_entry "${config_dir}/package-lists" -mindepth 1 ! -type f -print -quit || return 1
    [[ -z "${unexpected_entry}" ]] || return 1
    scorpionos_find_first unexpected_entry "${config_dir}/package-lists" -type f ! -name '*.list.chroot' -print -quit || return 1
    [[ -z "${unexpected_entry}" ]] || return 1
    scorpionos_find_first unexpected_entry "${config_dir}/package-lists" -type f -name '*.list.chroot' -print -quit || return 1
    [[ -n "${unexpected_entry}" ]]
}

# Write a complete manifest to an exclusive temporary file. pipefail ensures
# find, sort, and sha256sum/xargs failures cannot be hidden by a later stage.
scorpionos_generate_build_config_manifest_file() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local output_file="$2"
    (
        set -o pipefail
        cd -- "${config_dir}" || exit 1
        find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
    ) > "${output_file}"
}

scorpionos_write_build_config_manifest() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local manifest="$2"
    local temporary_manifest
    scorpionos_validate_build_config_layout "${config_dir}" || return 1
    [[ ! -e "${manifest}" && ! -L "${manifest}" ]] || return 1

    temporary_manifest="$(mktemp -- "${manifest}.tmp.XXXXXXXX")" || return 1
    if ! scorpionos_generate_build_config_manifest_file "${config_dir}" "${temporary_manifest}" ||
       [[ ! -s "${temporary_manifest}" ]]; then
        rm -f -- "${temporary_manifest}"
        return 1
    fi

    # A hard link publishes the complete file atomically and refuses to replace
    # a destination created concurrently after the initial absence check.
    if ! ln -- "${temporary_manifest}" "${manifest}"; then
        rm -f -- "${temporary_manifest}"
        return 1
    fi
    rm -- "${temporary_manifest}"
}

scorpionos_verify_build_config_manifest() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local manifest="$2"
    local temporary_manifest
    scorpionos_validate_build_config_layout "${config_dir}" || return 1
    [[ -f "${manifest}" && ! -L "${manifest}" && -s "${manifest}" ]] || return 1

    temporary_manifest="$(mktemp -- "${manifest}.verify.XXXXXXXX")" || return 1
    if ! scorpionos_generate_build_config_manifest_file "${config_dir}" "${temporary_manifest}"; then
        rm -f -- "${temporary_manifest}"
        return 1
    fi
    if ! cmp -s -- "${manifest}" "${temporary_manifest}"; then
        rm -f -- "${temporary_manifest}"
        return 1
    fi
    rm -- "${temporary_manifest}"
}
