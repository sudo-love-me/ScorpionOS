#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=../lib/snapshot-inputs.sh
. "${SCRIPT_DIR}/../lib/snapshot-inputs.sh"

assert_valid() {
    local value="$1"
    if ! scorpionos_validate_snapshot_timestamp "${value}"; then
        printf 'Expected valid snapshot timestamp: %s\\n' "${value}" >&2
        exit 1
    fi
}

assert_invalid() {
    local value="$1"
    if scorpionos_validate_snapshot_timestamp "${value}"; then
        printf 'Unexpectedly accepted snapshot timestamp: %s\\n' "${value}" >&2
        exit 1
    fi
}

assert_valid "20200101T000000Z"
assert_valid "20240229T235959Z"
assert_invalid ""
assert_invalid "20200101"
assert_invalid "20200230T000000Z"
assert_invalid "20200101T250000Z"
assert_invalid "20200101T000060Z"
assert_invalid "20200101T000000+0000"
assert_invalid "20200101T000000Z "
assert_invalid "99999999T999999Z"
assert_invalid "$(date -u -d '+1 hour' +%Y%m%dT%H%M%SZ)"

printf 'Snapshot timestamp validation tests passed.\\n'
