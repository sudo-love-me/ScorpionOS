# Phase 02 — Base Distribution and Image Pipeline

**Status:** Planned  
**Depends on:** Phases 00–01  
**Exit gate:** Repeatable, auditable bootable image with documented package provenance.

## Work packages
1. Confirm Fedora release and lifecycle policy at implementation time.
2. Choose image builder (evaluate mkosi, Fedora image tooling, and kiwi-ng against maintainability, reproducibility, UEFI support, and installer integration).
3. Define package groups: base, desktop, hardware, developer, AI optional, Amnesiac optional.
4. Define image variants: VM development image, live USB image, installed image, recovery image.
5. Configure locale, timezone defaults, users/groups, filesystem layout, services, kernel and initramfs.
6. Establish package signing, repository trust, pinned build inputs, build manifest, checksums, SBOM.
7. Build in clean CI and retain build logs and provenance.
8. Test image integrity and boot under QEMU/OVMF before physical hardware.

## Owner approvals
- Fedora release/base version and support lifecycle.
- Inclusion of proprietary firmware, codecs, or non-free components.
- Image telemetry, analytics, or online services.

## Acceptance criteria
- Same declared inputs produce equivalent/reproducible outputs to the defined standard.
- Image boots in UEFI VM and has verified checksum/signature process.
- Package list and license inventory are published.
- No installer or image build writes to a physical disk.
