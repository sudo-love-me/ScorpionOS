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

printf 'APT source audit tests passed.\n'
