# Phase 02 — Base Distribution and Image Pipeline

**Status:** Planned — Debian 13 (Trixie) live system  
**Depends on:** Phases 00–01  
**Primary build-tool candidate:** Debian `live-build` (proposed in [ADR 0006](../../decisions/0006-debian-live-image-builder-selection.md); not yet accepted)  
**Exit gate:** Auditable Debian live image that builds in a disposable VM, boots in a separate QEMU/OVMF VM, and demonstrates the declared no-host-disk-exposure baseline.

## 1. Base platform

1. Use Debian Stable; Debian 13 "Trixie" is the current baseline as of 2026-12-30. Track Debian security updates and the published support lifecycle rather than freezing an obsolete point release.
2. Target amd64 for the initial ThinkPad T480s development profile.
3. Keep KDE Plasma vs GNOME open until a later resource, accessibility, security-integration, and maintenance comparison.
4. Do not add proprietary/non-free firmware, codecs, third-party repositories, telemetry, or online services without separate review and owner approval.

## 2. Image-builder evaluation

1. Use Debian `live-build` as the first prototype candidate because it is maintained by Debian Live and is used for Debian Live image production.
2. Keep the decision provisional until the prototype evidence passes the gates in ADR 0006 and the project owner reviews it.
3. Retain `mmdebstrap` as a possible supporting tool for minimal/reproducible root filesystems, not as the initial end-to-end live ISO pipeline.
4. Do not carry forward the earlier Fedora-specific mkosi recommendation as evidence for Debian. mkosi and KIWI NG remain alternatives only if a concrete requirement demonstrates that live-build is unsuitable.
5. Record tool versions, source commit, package repositories, build configuration, package manifest, logs, output hash, and second-build comparison.

## 3. First prototype scope

The first prototype is deliberately minimal:
- Debian 13 amd64.
- No desktop environment.
- No Tor customization, persistence, cybersecurity toolkit, installer, non-free firmware, or third-party repositories.
- Standard Debian Live boot and a basic volatile session.
- Build and test only inside disposable Linux/QEMU VMs.
- No host block devices, USB passthrough, credential directories, or writable host folders attached to the build guest.
- No physical USB writing.

## 4. Build pipeline and supply-chain controls

1. Define explicit package selections and authenticated Debian archive sources.
2. Pin and record the build environment and package versions; generate a package manifest.
3. Keep image hooks minimal, reviewed, deterministic, and version-controlled. Treat all hooks as privileged code.
4. Use a clean disposable VM snapshot and bounded build timeout.
5. Capture non-secret logs and exact exit status. Reject missing metadata, failed dependency installation, nonzero build exit, missing/empty ISO, unexpected artifact type, checksum mismatch, or timeout.
6. Generate SHA-256 for the completed ISO and retain image size, manifest, source commit, and build provenance.
7. Build twice from the same pinned inputs. Compare outputs and investigate differences with `diffoscope` or equivalent. Do not claim bit-for-bit reproducibility without evidence.
8. Produce an SBOM and license inventory before adding non-base packages.

## 5. VM verification

1. Boot the generated ISO in a separate disposable QEMU/OVMF VM.
2. Do not attach any host block device, physical USB, shared writable folder, or host credential directory.
3. Record VM configuration, image hash, firmware mode, boot logs, and observed boot result.
4. Verify live root and volatile overlay behavior.
5. Confirm the guest cannot see or mount the host internal SSD.
6. Measure boot time, idle memory, and image size after the basic boot path is reliable.

## 6. Later work — not part of the first prototype

- Desktop profile and accessibility comparison.
- Hardware/firmware compatibility and non-free firmware review.
- Amnesia hardening, shutdown cleanup, no-host-write enforcement.
- Tor-first networking, DNS/IPv4/IPv6/UDP leak tests, and fail-closed behavior.
- Optional encrypted feature-scoped persistence and recovery.
- Curated defensive cybersecurity tools, provenance, license review, and isolation.
- Installer and internal-disk installation are not part of the initial product scope.

## Owner approvals

- Accepting the image-builder ADR after reviewing prototype evidence.
- Selecting the desktop environment.
- Proprietary/non-free firmware, codecs, and third-party repositories.
- Inclusion of cybersecurity tools with elevated or dual-use capabilities.
- Any telemetry, analytics, online service, or image-writing activity.
- Any physical USB write, firmware change, or internal-disk operation.

## Acceptance criteria

- The exact Debian release, package sources, tool versions, configuration, and build commit are recorded.
- A minimal image builds in a disposable VM with checked exit status, bounded timeout, non-secret logs, package manifest, and SHA-256 digest.
- A second build is compared; differences are investigated before any reproducibility claim.
- The image boots in a separate disposable UEFI VM with no host block device attached.
- Live filesystem and volatile overlay behavior are documented.
- No physical disk or USB write is performed.
- Test evidence is recorded against REQ-IMG-001 and TEST-IMG-BUILD-001; the ADR remains Proposed until owner review.
