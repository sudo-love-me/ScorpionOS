# Phase 02 — Base Distribution and Image Pipeline

**Status:** Planned — Debian-based live system  
**Depends on:** Phases 00–01  
**Exit gate:** Repeatable, auditable live image that boots in a disposable UEFI VM and demonstrates the declared no-host-disk-write baseline.

## Work packages

1. Confirm Debian Stable release, security support window, architecture, and upgrade lifecycle.
2. Evaluate image builders (including mkosi, Debian live-build, and KIWI NG) against Debian support, reproducibility, UEFI, live overlays, persistence integration, maintainability, and CI suitability. Existing Fedora-specific evaluation must not be treated as a final selection.
3. Define minimal base, desktop, hardware, development, privacy, and cybersecurity-tool package profiles.
4. Define live image layout, immutable/verified system image, volatile overlay, and separate encrypted persistence design.
5. Define package sources, repository trust, signing, pinned build inputs, build manifest, checksums, SBOM, and provenance.
6. Keep non-free firmware and codecs out unless individually reviewed, justified, licensed, and approved.
7. Build in an isolated, clean environment and retain logs and provenance.
8. Test image integrity and UEFI boot under QEMU/OVMF with no host block device attached.
9. Measure idle memory, boot time, and image size on the target profile.
10. Verify that internal host disks are not automatically mounted or written to in the live VM.

## Owner approvals

- Debian release/base version and support lifecycle.
- Proprietary/non-free firmware, codecs, and third-party repositories.
- Inclusion of cybersecurity tools with elevated or dual-use capabilities.
- Any telemetry, analytics, online service, or image-writing activity.

## Acceptance criteria

- Declared build inputs and provenance are recorded.
- Image boots in a disposable UEFI VM and integrity checks are documented.
- Package list, source, signatures, and license inventory are available.
- The live session has no host block device attached in VM tests.
- No physical disk or USB write is performed.
