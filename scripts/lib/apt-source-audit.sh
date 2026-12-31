#!/usr/bin/env bash
# Fail-closed audit of APT sources retained in a live-build chroot.

scorpionos_audit_apt_sources() {
    if [[ "$#" -ne 3 ]]; then
        return 1
    fi

    local apt_etc="$1"
    local debian_uri="$2"
    local security_uri="$3"
    [[ -d "${apt_etc}" && ! -L "${apt_etc}" ]] || return 1
    [[ "${debian_uri}" == https://snapshot.debian.org/archive/debian/*/ ]] || return 1
    [[ "${security_uri}" == https://snapshot.debian.org/archive/debian-security/*/ ]] || return 1

    # APT reads sources.list and direct entries in sources.list.d only.
    # Nested directories are not active source locations and fail closed.
    local sources_list="${apt_etc}/sources.list"
    local sources_dir="${apt_etc}/sources.list.d"
    [[ ! -L "${sources_list}" ]] || return 1
    [[ ! -e "${sources_list}" || -f "${sources_list}" ]] || return 1
    [[ ! -L "${sources_dir}" ]] || return 1
    [[ ! -e "${sources_dir}" || -d "${sources_dir}" ]] || return 1

    local -a source_files=()
    if [[ -f "${sources_list}" ]]; then
        source_files+=("${sources_list}")
    fi
    if [[ -d "${sources_dir}" ]]; then
        # Check find's status separately; an empty result must not hide traversal errors.
        local unexpected_entry
        unexpected_entry="$(find "${sources_dir}" -mindepth 1 -maxdepth 1 ! -type f -print -quit)" || return 1
        [[ -z "${unexpected_entry}" ]] || return 1

        unexpected_entry="$(find "${sources_dir}" -mindepth 1 -maxdepth 1 -type f ! -name '*.list' ! -name '*.sources' -print -quit)" || return 1
        [[ -z "${unexpected_entry}" ]] || return 1

        # Process substitution hides the producer's exit status. Capture the
        # NUL-delimited result in a private temporary file and check find directly.
        local source_file_list
        source_file_list="$(mktemp)" || return 1
        if ! find "${sources_dir}" -mindepth 1 -maxdepth 1 -type f \( -name '*.list' -o -name '*.sources' \) -print0 > "${source_file_list}"; then
            rm -f -- "${source_file_list}"
            return 1
        fi
        while IFS= read -r -d '' source_file; do
            source_files+=("${source_file}")
        done < "${source_file_list}"
        rm -f -- "${source_file_list}" || return 1
    fi
    (( ${#source_files[@]} > 0 )) || return 1

    awk -v debian_uri="${debian_uri}" -v security_uri="${security_uri}" '
        function trim(value) {
            sub(/^[[:space:]]+/, "", value)
            sub(/[[:space:]]+$/, "", value)
            return value
        }
        function accept_source(uri, suite, component) {
            if (component != "main") {
                invalid = 1
                return
            }
            if (uri == debian_uri && suite == "trixie") {
                debian_count++
            } else if (uri == security_uri && suite == "trixie-security") {
                security_count++
            } else {
                invalid = 1
            }
            total_count++
        }
        function finish_deb822() {
            if (!stanza_seen) return
            if (types_count != 1 || types != "deb" || uri_fields != 1 || uri_count != 1 ||
                suite_fields != 1 || suite_count != 1 || component_fields != 1 ||
                component_count != 1 || enabled_count > 1 ||
                (enabled_count == 1 && enabled != "yes")) {
                invalid = 1
            } else {
                accept_source(uri, suite, component)
            }
            stanza_seen = 0
            types = uri = suite = component = enabled = ""
            types_count = uri_fields = suite_fields = component_fields = enabled_count = 0
        }
        BEGIN {
            invalid = 0
            total_count = debian_count = security_count = 0
        }
        FNR == 1 {
            finish_deb822()
            is_deb822 = (FILENAME ~ /\.sources$/)
        }
        {
            line = $0
            sub(/[[:space:]]+#.*$/, "", line)
            line = trim(line)

            if (!is_deb822) {
                if (line == "" || line ~ /^#/) next
                # Source options can override APT trust and validation behavior.
                # This prototype deliberately permits no per-source options.
                if (line !~ /^deb[[:space:]]+/ || line ~ /^deb[[:space:]]+\[/) {
                    invalid = 1
                    next
                }
                sub(/^deb[[:space:]]+/, "", line)
                count = split(line, fields, /[[:space:]]+/)
                if (count != 3) {
                    invalid = 1
                    next
                }
                accept_source(fields[1], fields[2], fields[3])
                next
            }

            if (line == "") {
                finish_deb822()
                next
            }
            if (line ~ /^#/) next
            if (line ~ /^[[:space:]]/) {
                invalid = 1
                next
            }
            separator = index(line, ":")
            if (separator < 2) {
                invalid = 1
                next
            }
            key = tolower(substr(line, 1, separator - 1))
            value = trim(substr(line, separator + 1))
            stanza_seen = 1
            if (key == "types") {
                types_count++
                types = value
            } else if (key == "uris") {
                uri_fields++
                if (uri_fields != 1) invalid = 1
                uri_count = split(value, values, /[[:space:]]+/)
                uri = values[1]
            } else if (key == "suites") {
                suite_fields++
                if (suite_fields != 1) invalid = 1
                suite_count = split(value, values, /[[:space:]]+/)
                suite = values[1]
            } else if (key == "components") {
                component_fields++
                if (component_fields != 1) invalid = 1
                component_count = split(value, values, /[[:space:]]+/)
                component = values[1]
            } else if (key == "enabled") {
                enabled_count++
                enabled = tolower(value)
            } else {
                # Reject unknown fields, including Trusted and options that could
                # change signature, freshness, architecture, or package selection.
                invalid = 1
            }
        }
        END {
            finish_deb822()
            if (invalid || total_count != 2 || debian_count != 1 || security_count != 1) {
                print "APT source audit failed: expected exactly one Debian Trixie main source and one Debian Security Trixie-security main source with no per-source overrides." > "/dev/stderr"
                exit 1
            }
            print "APT source audit passed: exactly the two requested immutable Debian snapshot sources are active with no per-source overrides."
        }
    ' "${source_files[@]}"
}
