# PR #11 — Independent Technical Review

- Review ID: REV-SCO-PR-011
- Reviewed head at initial review: `053a9efcbb01fda4caf7571cd196b76a789e9778` (historical; see the dated current-head refresh below)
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

## Review refresh — current head `08b39eb833d93bd2d0c2ec9a4ea98675d6628f0a`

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
**Status:** Remediated in source; current-head CI retest passed

The builder copied the validated configuration with `cp -a`, which preserved the original checkout owner's ownership. Since the build runs as root, the unprivileged checkout owner could retain write access to copied configuration entries between validation and live-build consumption. This weakened the intended privileged trust boundary.

**Change:** The script now recursively transfers the copied configuration to root ownership without dereferencing symlinks, verifies every copied entry is root-owned, and only then re-verifies the SHA-256 manifest before running `lb config`.

**Retest evidence:** The current-head Documentation and governance workflow passed, including the build-script syntax and shell regression tests. The guarded VM build is still required to prove the exact source succeeds under the target Debian environment.

#### F-06 — Empty duplicate Deb822 identity fields could evade duplicate-field detection

**Severity:** Medium  
**Status:** Remediated in source; CI retest pending

The APT source parser used token counts as a proxy for whether `URIs`, `Suites`, and `Components` fields had already appeared. An empty first field produced a zero token count, so a second field could avoid duplicate detection. The final count checks limited exploitation but did not implement the stated strict duplicate-field policy.

**Change:** The parser now tracks field occurrence counts independently from parsed token counts and rejects duplicates even when the first value is empty. Regression cases cover empty-first duplicate `URIs`, `Suites`, and `Components` fields.

**Retest evidence:** The current-head Documentation and governance workflow passed, including the complete APT audit regression suite.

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

The exact current PR head `08b39eb833d93bd2d0c2ec9a4ea98675d6628f0a` has successful Documentation and governance, Rust, and CodeQL workflows. The CodeQL check reports no new alerts for this PR. CI status is **PASS** for the configured checks only; this does not establish runtime build, reproducibility, or boot acceptance.

### Current merge decision

**NOT APPROVED FOR MERGE.** F-05 and F-06 are remediated and the current-head CI regression checks pass. The original high-severity build/second-build/UEFI acceptance blockers F-01 through F-03 remain open. The PR also remains draft and targets `architecture/tails-inspired-live-privacy-pivot`, not `main`.

No successful guarded ISO build, reproducibility comparison, or conclusive UEFI boot is claimed by this refresh.

## Current review audit — 2026-12-31

### Exact reviewed PR head and CI evidence

- PR: #11
- Head SHA: `08b39eb833d93bd2d0c2ec9a4ea98675d6628f0a`
- Base: `architecture/tails-inspired-live-privacy-pivot`
- PR state: open, draft
- GitHub mergeable: true (platform mergeability only; not a technical approval)
- Documentation and governance workflow: success, run [52963292626](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52963292626)
- Rust workflow: success, run [52963292657](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52963292657)
- CodeQL workflow: success, run [52963292592](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52963292592)
- CodeQL check: success; no new alerts reported for this PR.

### Additional source-level observations

- The privileged build configuration copy is root-owned before manifest re-verification; current-head shell CI exercises the helper tests, but does not execute the root-only copy/chown path in the actual target VM.
- The APT audit parser rejects unknown Deb822 fields and duplicate identity fields, including empty-first duplicate cases. Current-head regression suite passed.
- The build script still relies on post-build inspection of the chroot APT source files and retained InRelease files. The real build is needed to confirm that the actual live-build version produces the expected paths and filenames.
- The build script writes package inventory and hashes, but does not yet produce a signed provenance attestation. Hashes provide integrity comparison, not publisher authenticity.
- The current PR does not provide a second clean build comparison or successful OVMF boot evidence.

### Current decision

**NOT APPROVED FOR MERGE.** CI is green on the exact PR head, and the two source defects F-05/F-06 have passing regression tests. F-01/F-02/F-03 remain high-severity release acceptance blockers. Keep the PR draft until the guarded ISO build, independent rebuild, and UEFI boot gates pass. No merge to `main` is authorized by this review.

### F-07 — Root build sourced mutable helper code from a user-owned checkout

**Severity:** High  
**Status:** Source-level mitigation implemented; target-VM verification pending

The root-only build script sourced helper libraries from the repository checkout and later sourced the APT audit helper after the build. The earlier implementation allowed a non-root-owned checkout and used `runuser` only for Git metadata inspection. That did not protect the sourced helper files from concurrent replacement by the checkout owner while the build ran as root.

**Impact:** A local unprivileged user with write access to the checkout could potentially replace a helper before it was sourced by the privileged build, crossing the intended user/root trust boundary.

**Remediation:** Before sourcing any repository-controlled helper, the script now requires the complete checkout to be root-owned and rejects any group/world-writable entry. Git metadata is then inspected directly from this trusted checkout. The build documentation now requires a fresh root-owned clone of the exact reviewed commit in the disposable VM.

**Verification:** Current CI can verify Bash syntax and helper regression tests, but cannot prove the target VM checkout ownership and root execution path. The exact commit must be cloned root-owned in the disposable Debian VM and the guarded build must confirm the preflight passes. This changes the operator prerequisite: a normal user-owned working checkout is intentionally rejected.




## Current-head reassessment — 2027-01-01

- PR #11 head verified from GitHub: `d7d0710b712f5afa037e54d368a60a9cd49fce59`.
- PR remains open and draft; base branch is `architecture/tails-inspired-live-privacy-pivot`. GitHub's `mergeable: true` is platform mergeability only, not technical approval.
- Exact-head configured workflow results:
  - Rust checks: success, run [52964672030](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52964672030).
  - CodeQL security analysis: success, run [52964672084](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52964672084).
  - Documentation and governance: success, run [52964671992](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52964671992).
- The exact-head Rust workflow includes `cargo test --workspace --locked`; its success means the earlier incomplete-Cargo.lock finding is not reproduced on this head and should not remain an active blocker without new contrary evidence.
- The concern that `--updates true` necessarily introduces a third source remains unproven. The actual guarded build must establish the effective APT source set and validate retained metadata.
- No guarded build, second-build reproducibility comparison, or conclusive current-artifact UEFI boot evidence has been produced. F-01 through F-03 remain open acceptance blockers.
- Secret scanning/push protection and Dependabot settings remain unverified. ShellCheck SC2155 also requires a fresh exact-head run before being treated as an active finding.
- **Decision: NOT APPROVED FOR MERGE.** The runtime acceptance blockers remain unchanged.

The historical review sections above are retained as historical evidence; this section is the current-head status and supersedes older head/CI snapshots.
