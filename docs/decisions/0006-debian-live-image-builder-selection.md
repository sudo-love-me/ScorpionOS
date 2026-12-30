# ADR 0006 — Debian Live Image Builder Selection

- **Status:** Proposed — owner review required after prototype evidence
- **Date:** 2026-12-30
- **Decision owner:** Project owner
- **Related decision:** [ADR 0005 — Tails-Inspired Privacy-First Live Operating System](0005-tails-inspired-live-privacy-architecture.md)
- **Scope:** Phase 02 image construction only; this ADR does not authorize physical media writes.

## Context

ScorpionOS has an owner-approved Debian Stable, live-first direction. The project needs a maintainable way to assemble a bootable live image with a read-only compressed root filesystem, a volatile writable session layer, UEFI boot support, package profiles, and later integration points for amnesia and Tor enforcement.

The first build must be reproducible enough to audit, run in a disposable environment, and must not attach or modify the host's internal disk. The project has one primary laptop, so VM-first work is mandatory.

As of this ADR, Debian 13 "Trixie" is the current stable release. Debian publishes amd64 live images and provides multiple desktop variants, including KDE Plasma and GNOME. Debian's own Live project maintains `live-build` and uses it to construct Debian Live images. The Trixie `live-build` package is available from the Debian archive. See the official references at the end of this ADR.

## Decision proposal

Use **Debian `live-build` as the primary candidate and first prototype tool** for ScorpionOS live ISO construction.

This is a provisional tool selection, not an accepted final implementation decision. The selection becomes accepted only after the prototype satisfies the acceptance gates below and the project owner reviews the evidence.

The first prototype must be intentionally minimal:
- Debian 13 (Trixie) amd64 base.
- No desktop environment initially; desktop choice remains open under ADR 0005.
- No Tor customization, persistence, cybersecurity toolkit, installer, proprietary firmware, or third-party repositories.
- Standard Debian live boot components and a basic volatile live session.
- Build and run only inside a disposable Linux VM; do not pass through host block devices.
- Store the build configuration, package manifest, logs, image hash, and exact source commit as evidence.
- Do not write the resulting ISO to a physical USB.

## Options considered

### Option A — Debian live-build (preferred prototype)

**Advantages**
- Maintained by the Debian Live project and specifically designed to build Debian live systems from a configuration directory.
- Used by Debian's own live-image production workflow.
- Provides live boot and image construction concepts directly relevant to the ScorpionOS product.
- Supports customization of package selection and image configuration without inventing a new image framework.
- Has official documentation and a package in Debian Stable.

**Disadvantages and controls**
- The tool is primarily shell-based and requires careful review of hooks and configuration.
- Building requires a Linux environment with root-capable build operations and a mount point with appropriate `dev` and `exec` behavior.
- Reproducibility is not automatic. Debian's reproducible-live-image tracking notes that Trixie 13.2 images had minor non-reproducible boot-screen/firmware-pattern differences even though the core SquashFS image was reproducible. ScorpionOS must verify its own artifacts and not claim bit-for-bit reproducibility without a two-build comparison.
- Hooks run with elevated privileges during image construction. Only reviewed, minimal, deterministic hooks may be added.

### Option B — mmdebstrap plus custom live-image assembly

**Advantages**
- Useful for building minimal Debian root filesystems and supports unprivileged operation in applicable modes.
- Can produce reproducible chroots when `SOURCE_DATE_EPOCH` is set.
- Provides flexibility for future immutable-system or specialized image experiments.

**Disadvantages**
- It is a bootstrap/root-filesystem tool, not a complete Debian Live image pipeline.
- ScorpionOS would need to own more of the bootloader, initramfs, live overlay, and image assembly integration.
- That extra custom integration increases early project risk and maintenance burden.

**Disposition:** Retain as a supporting tool for future experiments, not the first live ISO builder.

### Option C — mkosi

**Advantages**
- Strong system-image workflow for systemd-oriented systems and multiple output formats.
- Useful for VM, disk-image, and container workflows.

**Disadvantages**
- Not the Debian Live project's native end-to-end live-media workflow.
- ScorpionOS would need to validate its live boot, volatile overlay, and persistence integration independently.
- The earlier mkosi evaluation was Fedora-oriented and cannot be carried forward as proof of Debian suitability.

**Disposition:** Do not select for the first ScorpionOS live ISO prototype. Reconsider only if live-build cannot meet a documented requirement.

### Option D — KIWI NG

**Advantages**
- Mature image-building system with several image formats and deployment targets.
- Could be useful if ScorpionOS later needs a broader image matrix.

**Disadvantages**
- Adds another image-description ecosystem and operational concepts before the basic Debian Live path is proven.
- No demonstrated advantage for this project's first Debian live ISO prototype.

**Disposition:** Do not select for the first prototype.

## Prototype acceptance gates

The tool selection may be changed only with documented evidence. The prototype must demonstrate all of the following:

1. A clean, disposable Debian 13 amd64 VM can install the required build dependencies and run the build.
2. The build uses only configured Debian archive sources; no unreviewed third-party repository is added.
3. Package selections are explicit and produce a machine-readable package manifest.
4. The build completes with a recorded exit status, bounded timeout, and retained non-secret logs.
5. The resulting ISO has a SHA-256 digest and recorded size.
6. A second build from the same pinned inputs is compared; any non-identical output is analyzed with `diffoscope` or equivalent before making reproducibility claims.
7. The ISO boots in a separate disposable QEMU/OVMF VM with no host block device attached.
8. The live root and volatile overlay behavior are documented; no internal host storage is exposed to the guest.
9. Failure paths are explicit: dependency installation failure, missing source metadata, nonzero build exit, missing/empty ISO, checksum mismatch, timeout, and VM boot failure all fail closed.
10. The 90% device-test batch readiness policy is satisfied before any physical device test is planned. Physical USB writes still require separate explicit owner approval.

A passing build command alone is not a passing prototype. Boot and storage-isolation evidence are required.

## Security and operational controls

- Build in a disposable VM snapshot. Do not run build hooks on the Windows host.
- Do not attach host disks, USB devices, shared writable folders, or credential-bearing directories to the build VM.
- Use Debian archive metadata and authenticated APT transport; record the repository configuration and package versions.
- Do not embed credentials, signing private keys, recovery secrets, or personal data in the image or build logs.
- Keep hooks minimal, version-controlled, reviewed, and deterministic. Reject shell commands whose target paths or device identifiers are not fixed and validated.
- Use explicit timeouts, check every exit code, verify expected artifact type and nonzero size, and hash the completed artifact.
- On any unexpected output, timeout, missing artifact, or integrity mismatch, stop; do not automatically retry a destructive operation.
- Do not claim anonymity, amnesia, or no-host-write security from a booting prototype. Those are separate requirements and tests.

## Consequences

**Positive**
- Uses the Debian project's native live-system tooling and reduces custom boot/image plumbing.
- Allows the team to focus on security architecture rather than building an image framework.
- Keeps the first test scope small and compatible with VM-first development.

**Negative / trade-offs**
- Requires a Linux VM with enough disk space and memory for package extraction and image assembly.
- Root-capable build steps and shell hooks increase the importance of isolation and code review.
- Reproducibility needs deliberate verification and may not be bit-for-bit for every image component.
- Later Tor, amnesia, persistence, desktop, and tool integration will require additional design and testing.

## Official references

- Debian Live manual: https://live-team.pages.debian.net/live-manual/html/live-manual.en.html
- Debian Live package in Trixie: https://packages.debian.org/trixie/live-build
- Debian Trixie release information and lifecycle: https://www.debian.org/releases/trixie/index
- Debian Live reproducible image status: https://wiki.debian.org/ReproducibleInstalls/LiveImages
- Debian mmdebstrap and reproducible installation notes: https://wiki.debian.org/ReproducibleInstalls

## Approval record

No owner approval of the builder has been recorded yet. ADR 0005 authorizes the Debian live-first product direction, but not this specific tool choice. The project owner must review the prototype evidence before this ADR changes to **Accepted**.
