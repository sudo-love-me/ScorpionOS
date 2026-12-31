# PR #11 — Independent Technical Review

- Review ID: REV-SCO-PR-011
- Reviewed head: `053a9efcbb01fda4caf7571cd196b76a789e9778` (latest review refresh; re-run CI evidence pending)
- Reviewed: 2026-12-31 (refreshed after CI and build-script hardening commits)
- Reviewer: ChatGPT (automated technical review; not a human independent maintainer)
- Decision: **NOT APPROVED FOR MERGE**

## Scope reviewed

Reviewed the complete PR changed-file inventory (25 files), with focused inspection of:
- `scripts/build-live-image.sh`
- `scripts/lib/snapshot-inputs.sh`
- `scripts/lib/build-config.sh`
- `scripts/lib/apt-source-audit.sh`
- shell regression tests and documentation workflow
- CodeQL, Rust, and documentation workflow definitions
- package allowlist, build procedure, risk register, test register, AI work register, and engineering baseline

## CI evidence

All configured required workflows passed on the reviewed head:
- Documentation and governance: [52950312399](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312399)
- Rust checks: [52950312406](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312406)
- CodeQL security analysis: [52950312381](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312381)

This is evidence of the configured CI jobs completing successfully on the exact reviewed commit. It is not evidence of a successful live-build ISO, reproducibility, UEFI boot, hardware compatibility, or a vulnerability-free repository.

## Findings

### F-01 — Current guarded ISO build is not verified

**Severity:** High  
**Status:** Open; acceptance blocker

The CI workflows validate Rust, documentation/registers, YAML, Bash syntax, shell helper tests, and configured CodeQL analyses. They do not execute the privileged Debian live-build script. The current guarded script has not produced an evidence-linked ISO with its build metadata, logs, package manifest, package-version inventory, retained signed Release metadata, and checksum.

**Required evidence:** Run the exact reviewed source in the disposable Debian 13 amd64 build VM; preserve the full build evidence; record exact exit status and artifact hash. Do not run on the Windows host or expose physical disks/USB devices.

### F-02 — Reproducibility is not established

**Severity:** High  
**Status:** Open; acceptance blocker

A single successful build would not establish reproducibility. The project must run a second clean build using the same immutable build inputs and compare artifact hashes and explain any differences. Build-time bootstrap and chroot mirrors are configured to use the validated immutable Debian and Debian Security snapshot timestamps. The final image's `--mirror-binary*` values are runtime APT mirrors, not build-time package inputs.

### F-03 — UEFI boot is not verified

**Severity:** High  
**Status:** Open; acceptance blocker

The historical ISO has BIOS and UEFI El Torito entries, but previous QEMU/OVMF attempts did not demonstrate a successful live-boot hand-off. No current guarded-build artifact has completed a conclusive UEFI boot test.

**Required evidence:** Boot the newly built ISO with QEMU/OVMF in a disposable environment, capture the exact command and versions, and demonstrate the live environment reaches its expected console/login state. Do not attach host block devices or USB storage.

### F-04 — Repository security settings remain partially unverified

**Severity:** Medium  
**Status:** Open; non-blocking to this prototype review but must be tracked

Secret scanning/push protection and Dependabot alert/security-update settings have not been verified through the available repository read interface. CodeQL workflow success does not prove these repository settings are enabled, nor does it prove no vulnerabilities exist.

## Mirror configuration correction

An earlier review hypothesis treated `--mirror-binary` and `--mirror-binary-security` as build-time package sources. That interpretation was incorrect. Debian live-build documentation defines these options as the mirrors placed in the final binary image for use at runtime; bootstrap/chroot options govern build-time retrieval. Therefore the current official runtime mirror values are not a reproducibility defect and are intentionally retained. No source change is warranted for this point.

References:
- [Debian Live Manual — Distribution mirrors](https://live-team.pages.debian.net/live-manual/html/live-manual/customizing-package-installation.en.html)
- [Debian Trixie lb_config(1)](https://manpages.debian.org/trixie/live-build/lb_config.1.en.html)

## Positive controls observed

- Root-only builder with fixed PATH, strict Debian 13 Trixie amd64 guard, bounded timeout, clean checkout requirement, and dedicated root-owned output directory.
- Build configuration allowlist rejects unexpected configuration content, symlinks, special files, and group/world-writable inputs; copied configuration is checked against a SHA-256 manifest before privileged live-build execution.
- Build-time Debian and Debian Security snapshot timestamps are validated; APT signature verification remains enabled.
- Post-build APT source audit fails closed and requires the two selected snapshot sources with the expected suites and `main` component.
- Shell regression suites exercise validation and failure paths; CI passed on the reviewed head.
- No host block device, USB write, firmware change, or internal-disk operation is part of the guarded build script.

These controls reduce specific risks but do not replace an actual build and boot test.

## Merge decision

**Do not merge PR #11 at this time.** The PR remains draft and the current guarded ISO build, second-build comparison, and conclusive UEFI boot evidence are outstanding. The decision is based on those substantive verification gaps, not on the incorrectly identified runtime mirror concern.

Re-review is required after F-01 through F-03 have evidence. The assistant's review is a technical assessment and does not constitute an independent human maintainer approval or project-owner acceptance where governance requires those separately.

## Review refresh — current head `053a9efcbb01fda4caf7571cd196b76a789e9778`

### Additional files and paths re-inspected

The refresh included the current versions of:
- `scripts/build-live-image.sh`
- `scripts/lib/snapshot-inputs.sh`
- `scripts/lib/build-config.sh`
- `scripts/lib/apt-source-audit.sh`
- `scripts/ci/test_snapshot_inputs.sh`
- `scripts/ci/test_build_config.sh`
- `scripts/ci/test_apt_source_audit.sh`
- `.github/workflows/docs.yml`
- `.github/workflows/rust.yml`
- `.github/workflows/codeql.yml`
- package allowlist and build procedure

### New findings from the refresh

#### F-05 — User-owned copied build configuration remained mutable during privileged use

**Severity:** High  
**Status:** Remediated in source; CI retest pending

The builder copied the validated configuration with `cp -a`, which preserved the original checkout owner's ownership. Since the build runs as root, the unprivileged checkout owner could retain write access to copied configuration entries between validation and live-build consumption. This weakened the intended privileged trust boundary.

**Change:** The script now recursively transfers the copied configuration to root ownership without dereferencing symlinks, verifies every copied entry is root-owned, and only then re-verifies the SHA-256 manifest before running `lb config`.

**Retest required:** Current-head documentation workflow must pass its shell regression suite. The guarded VM build must then prove the exact current source succeeds with the new ownership handling.

#### F-06 — Empty duplicate Deb822 identity fields could evade duplicate-field detection

**Severity:** Medium  
**Status:** Remediated in source; CI retest pending

The APT source parser used token counts as a proxy for whether `URIs`, `Suites`, and `Components` fields had already appeared. An empty first field produced a zero token count, so a second field could avoid duplicate detection. The final count checks limited exploitation but did not implement the stated strict duplicate-field policy.

**Change:** The parser now tracks field occurrence counts independently from parsed token counts and rejects duplicates even when the first value is empty. Regression cases cover empty-first duplicate `URIs`, `Suites`, and `Components` fields.

**Retest required:** Current-head documentation workflow must pass the complete APT audit test suite.

### CodeQL action pin verification

The CodeQL init and analyze actions are pinned to immutable commit:
`github/codeql-action@536ab0cf61cdc964bbc218ac93b5274e7c297b2c`.

Verification performed against the upstream `github/codeql-action` repository:
- The upstream `v4` tag resolved to annotated tag object `1ae25a2e63a270ed588caaa7e9f2d4e9e29179c2`.
- That tag object points to commit `536ab0cf61cdc964bbc218ac93b5274e7c297b2c`.
- GitHub reports the commit signature as verified (`reason: valid`).
- The annotated tag object itself was reported unsigned; the pin is the exact commit SHA and the commit signature was independently verified.

The checkout action remains pinned to `11bd71901bbe5b1630ceea73d27597364c9af683` with its v4.2.2 release comment.

### Current CI state at refresh

The changes after the earlier green head trigger fresh workflows. No result on an earlier SHA is transferable to this head. The exact current head must have successful Documentation and governance, Rust, and CodeQL runs before the CI status can be marked PASS. Until those runs finish, CI status is **NOT VERIFIED**.

### Current merge decision

**NOT APPROVED FOR MERGE.** F-05 and F-06 have code remediations but need current-head CI retest. The original high-severity build/second-build/UEFI acceptance blockers F-01 through F-03 remain open. The PR also remains draft and targets `architecture/tails-inspired-live-privacy-pivot`, not `main`.

No successful guarded ISO build, reproducibility comparison, or conclusive UEFI boot is claimed by this refresh.

