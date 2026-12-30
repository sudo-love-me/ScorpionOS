# Phase 02 — Base Distribution and Image Pipeline

**Status:** Planned — tool evaluation documented; owner decision pending  
**Depends on:** Phases 00–01  
**Exit gate:** Repeatable, auditable bootable image with documented package provenance.

## Current design status

The initial platform direction is Fedora-based Linux. The image-builder options have been researched in [ADR 0004](../../decisions/0004-image-builder-selection.md). That ADR is **Proposed**, not accepted. It recommends evaluating mkosi first for a disposable UEFI VM prototype, but this recommendation is not authorization to build or write an image.

## Work packages

1. Confirm Fedora release and lifecycle policy at implementation time.
2. Obtain owner approval for an image-builder ADR after reviewing the candidate comparison and prototype scope.
3. If approved, evaluate mkosi first for a VM-only image; retain Fedora Image Builder/osbuild and KIWI NG as alternatives if required artifact support, reproducibility, or maintenance proves inadequate.
4. Define package groups: base, desktop, hardware, developer, AI optional, Amnesiac optional.
5. Define image variants separately: disposable VM development image, live USB image, installed image, and recovery image. A VM build does not establish live USB or installer support.
6. Configure locale, timezone defaults, users/groups, filesystem layout, services, kernel, and initramfs.
7. Establish package signing, repository trust, pinned build inputs, build manifest, checksums, and SBOM.
8. Build in a clean isolated environment and retain build logs and provenance.
9. Test image integrity and boot under QEMU/OVMF before any physical hardware.
10. Establish artifact retention, vulnerability review, license inventory, and a documented rollback/rebuild procedure.

## Owner approvals

- Fedora release/base version and support lifecycle.
- Acceptance of ADR 0004 and the exact image-builder prototype scope.
- Inclusion of proprietary firmware, codecs, or non-free components.
- Image telemetry, analytics, or online services.
- Any operation that writes an image to a USB device or physical disk.

## Acceptance criteria

- Declared inputs produce equivalent/reproducible outputs to a documented and realistically testable standard.
- The VM image boots in UEFI firmware and has a verified checksum/signature process.
- Package list, package provenance, and license inventory are published.
- Build logs and tool versions are retained against the exact source commit.
- The build pipeline has no physical-disk target and cannot silently select one.
- Live USB, installer, recovery, and hardware support each have independent evidence before being called supported.
