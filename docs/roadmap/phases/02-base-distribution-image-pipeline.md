# Phase 02 — Debian 13 Base Distribution and Live-Image Pipeline

**Status:** Planned  
**Depends on:** Phases 00–01  
**Exit gate:** Repeatable, auditable Debian 13 live image with documented package provenance.

## Work packages

1. Use Debian 13 (Trixie), amd64, as the proposed initial live-image base.
2. Pin and verify the live-build version used by the build pipeline.
3. Use one immutable snapshot.debian.org timestamp for all build-time Debian
   package sources; do not mix snapshot timestamps or mutable archive sources.
4. Set SOURCE_DATE_EPOCH from a documented source value and record it in the
   build manifest.
5. Define minimal package and service allowlists for the common live base.
6. Keep build-time repositories distinct from runtime repositories embedded
   in the live image; document and verify both.
7. Verify APT Release metadata signatures and package hashes; record exact
   package versions and source metadata.
8. Build in a disposable clean Debian 13 environment and retain logs,
   provenance, package inventory, checksums, and SBOM inputs.
9. Perform a second independent clean build and compare outputs with diffoscope.
10. Classify all differences. Do not assume boot-screen or firmware differences
    are acceptable without identifying the exact files and proving the core
    system image is equivalent.
11. Boot the resulting image under QEMU/OVMF with no host disks attached.

## Scope exclusions

This phase produces a live image only. It does not build an installer, an
installed-system image, or any workflow that partitions or writes to a
physical internal disk.

## Owner approvals

Adding non-free firmware, proprietary components, telemetry, analytics, or
online services requires explicit review and approval.

## Acceptance criteria

- A clean Debian 13 build succeeds using pinned tooling and one immutable
  build-time snapshot.
- SOURCE_DATE_EPOCH and all build inputs are recorded.
- A second clean build completes; diffoscope output is retained and every
  material difference is classified.
- The core filesystem image and package inventory meet the documented
  reproducibility criteria.
- QEMU/OVMF boot reaches the documented hand-off state with no host block
  devices attached.
- Package provenance, licenses, checksums, and SBOM are recorded.
- No build or test writes to a physical disk.
