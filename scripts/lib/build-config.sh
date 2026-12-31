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

scorpionos_write_build_config_manifest() {
    if [[ "$#" -ne 2 ]]; then
        return 1
    fi

    local config_dir="$1"
    local manifest="$2"
    scorpionos_validate_build_config_layout "${config_dir}" || return 1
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
    scorpionos_validate_build_config_layout "${config_dir}" || return 1
    [[ -f "${manifest}" && ! -L "${manifest}" && -s "${manifest}" ]] || return 1

    cmp -s -- "${manifest}" <(
        cd -- "${config_dir}" || exit 1
        find . -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
    )
}
