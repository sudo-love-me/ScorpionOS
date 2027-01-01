#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=../lib/apt-source-audit.sh
. "${SCRIPT_DIR}/../lib/apt-source-audit.sh"

TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "${TEST_ROOT}"' EXIT
APT_ETC="${TEST_ROOT}/etc/apt"
DEBIAN_URI="https://snapshot.debian.org/archive/debian/20261230T000000Z/"
SECURITY_URI="https://snapshot.debian.org/archive/debian-security/20261230T000000Z/"

fail() {
    printf 'APT source audit test failed: %s\n' "$*" >&2
    exit 1
}

mkdir -p -- "${APT_ETC}/sources.list.d"
cat > "${APT_ETC}/sources.list" <<EOF
deb ${DEBIAN_URI} trixie main
deb ${SECURITY_URI} trixie-security main
EOF
scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null || fail "valid legacy sources.list rejected"

printf 'deb https://deb.debian.org/debian/ trixie main\n' >> "${APT_ETC}/sources.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "unexpected Debian mirror accepted"
fi
sed -i '$d' "${APT_ETC}/sources.list"

printf 'deb ${DEBIAN_URI} trixie main contrib\n' >> "${APT_ETC}/sources.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "additional archive component accepted"
fi
sed -i '$d' "${APT_ETC}/sources.list"

rm -- "${APT_ETC}/sources.list"
cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null || fail "valid Deb822 sources rejected"

# The final source-file enumeration must propagate find failures as well.
find() {
    local argument
    for argument in "$@"; do
        if [[ "${argument}" == "-print0" ]]; then
            return 1
        fi
    done
    command find "$@"
}
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "APT source audit accepted a failed source-file enumeration"
fi
unset -f find

printf '\nTypes: deb\nURIs: https://example.invalid/debian/\nSuites: trixie\nComponents: main\n' >> "${APT_ETC}/sources.list.d/debian.sources"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "unexpected Deb822 repository accepted"
fi

rm -- "${APT_ETC}/sources.list.d/debian.sources"
printf 'deb ${DEBIAN_URI} trixie main\n' > "${APT_ETC}/sources.list"
ln -s -- sources.list "${APT_ETC}/sources.list.d/unsafe.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "symbolic-link APT source accepted"
fi

# Reject legacy source options that can bypass APT authentication.
rm -f -- "${APT_ETC}/sources.list.d/unsafe.list"
cat > "${APT_ETC}/sources.list" <<EOF
deb [trusted=yes] ${DEBIAN_URI} trixie main
deb ${SECURITY_URI} trixie-security main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "legacy trusted=yes source option accepted"
fi

# Reject Deb822 trust bypasses and unknown fields.
cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main
Trusted: yes

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "Deb822 Trusted: yes field accepted"
fi

# Reject invalid and duplicate Enabled fields.
cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main
Enabled: maybe

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "invalid Deb822 Enabled value accepted"
fi

cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main
Enabled: yes
Enabled: yes

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "duplicate Deb822 Enabled field accepted"
fi

# An empty first Types field must not let a duplicate field bypass validation.
cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types:
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "duplicate Deb822 Types field with an empty first value accepted"
fi

# Empty first values must not allow duplicate Deb822 identity fields.
cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs:
URIs: ${DEBIAN_URI}
Suites: trixie
Components: main

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "duplicate Deb822 URIs field with an empty first value accepted"
fi

cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites:
Suites: trixie
Components: main

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "duplicate Deb822 Suites field with an empty first value accepted"
fi

cat > "${APT_ETC}/sources.list.d/debian.sources" <<EOF
Types: deb
URIs: ${DEBIAN_URI}
Suites: trixie
Components:
Components: main

Types: deb
URIs: ${SECURITY_URI}
Suites: trixie-security
Components: main
EOF
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "duplicate Deb822 Components field with an empty first value accepted"
fi

# Reject a symlinked sources.list.d directory.
rm -f -- "${APT_ETC}/sources.list"
rm -rf -- "${APT_ETC}/sources.list.d"
ln -s -- "${TEST_ROOT}" "${APT_ETC}/sources.list.d"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "symlinked sources.list.d directory accepted"
fi

# Reject nested directories and unrecognized files in sources.list.d.
rm -- "${APT_ETC}/sources.list.d"
mkdir -- "${APT_ETC}/sources.list.d"
cat > "${APT_ETC}/sources.list" <<EOF
deb ${DEBIAN_URI} trixie main
deb ${SECURITY_URI} trixie-security main
EOF
mkdir -- "${APT_ETC}/sources.list.d/nested"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "nested source directory accepted"
fi
rmdir -- "${APT_ETC}/sources.list.d/nested"
printf 'not an APT source\\n' > "${APT_ETC}/sources.list.d/ignored.conf"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "unrecognized file in sources.list.d accepted"
fi
rm -- "${APT_ETC}/sources.list.d/ignored.conf"

# Reject unsafe top-level sources.list objects.
rm -f -- "${APT_ETC}/sources.list"
rm -rf -- "${APT_ETC}/sources.list.d"
mkdir -- "${APT_ETC}/sources.list.d"
printf 'deb ${DEBIAN_URI} trixie main\ndeb ${SECURITY_URI} trixie-security main\n' > "${TEST_ROOT}/valid-sources.list"
ln -s -- "${TEST_ROOT}/valid-sources.list" "${APT_ETC}/sources.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "symlinked top-level sources.list accepted"
fi
rm -- "${APT_ETC}/sources.list"
mkdir -- "${APT_ETC}/sources.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "directory used as top-level sources.list accepted"
fi
rmdir -- "${APT_ETC}/sources.list"
mkfifo -- "${APT_ETC}/sources.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "FIFO used as top-level sources.list accepted"
fi
rm -- "${APT_ETC}/sources.list"
mv -- "${TEST_ROOT}/valid-sources.list" "${APT_ETC}/sources.list"

# Reject special objects directly inside sources.list.d.
mkfifo -- "${APT_ETC}/sources.list.d/unsafe.list"
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "FIFO APT source entry accepted"
fi
rm -- "${APT_ETC}/sources.list.d/unsafe.list"

# A failure to create the enumeration temporary file must fail closed.
mktemp() {
    return 1
}
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "APT source audit accepted a failed temporary-file creation"
fi
unset -f mktemp

# A failed enumeration must remove the temporary file it created.
APT_AUDIT_TEMP_FILE="${TEST_ROOT}/apt-source-enumeration.tmp"
mktemp() {
    : > "${APT_AUDIT_TEMP_FILE}" || return 1
    printf '%s\n' "${APT_AUDIT_TEMP_FILE}"
}
find() {
    local argument
    for argument in "$@"; do
        if [[ "${argument}" == "-print0" ]]; then
            return 1
        fi
    done
    command find "$@"
}
if scorpionos_audit_apt_sources "${APT_ETC}" "${DEBIAN_URI}" "${SECURITY_URI}" >/dev/null 2>&1; then
    fail "APT source audit accepted failed enumeration after temporary-file creation"
fi
[[ ! -e "${APT_AUDIT_TEMP_FILE}" ]] || fail "APT source audit left its enumeration temporary file after failure"
unset -f mktemp find

printf 'APT source audit tests passed.\n'
