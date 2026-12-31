#!/usr/bin/env bash
# Validate immutable Debian snapshot timestamps without modifying the caller's environment.
scorpionos_validate_snapshot_timestamp() {
    if [[ "$#" -ne 1 ]]; then
        return 1
    fi

    local value="$1"
    local parsed
    local current_utc

    [[ "${value}" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || return 1
    parsed="$(date -u -d "${value:0:8} ${value:9:2}:${value:11:2}:${value:13:2}" +%Y%m%dT%H%M%SZ 2>/dev/null)" || return 1
    [[ "${parsed}" == "${value}" ]] || return 1

    current_utc="$(date -u +%Y%m%dT%H%M%SZ)" || return 1
    [[ "${value}" < "${current_utc}" ]]
}
