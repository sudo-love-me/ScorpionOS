# PR #11 — Independent Technical Review

- Review ID: REV-SCO-PR-011
- Reviewed head: `187ea98ab79670f83ea508b9c6baec3e3d8ef376`
- Reviewed: 2026-12-31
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
