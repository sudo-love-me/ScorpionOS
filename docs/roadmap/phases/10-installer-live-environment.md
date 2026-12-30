# Phase 10 — Live Environment, USB Lifecycle and Recovery

**Status:** Planned — live-first; no internal installer in initial product  
**Depends on:** Phases 02–09  
**Exit gate:** Safe, verifiable live-media lifecycle with documented recovery and no silent host-disk writes.

## Work packages

1. Build the live environment and hardware compatibility diagnostics.
2. Define download verification, signature/checksum validation, and provenance display.
3. Write a safe USB creation guide that identifies the exact removable target and warns that writing overwrites it.
4. Do not implement unattended USB writing or automatic target selection.
5. Keep the host's internal storage unmounted and protected in the live profile.
6. Define boot failure, corrupted image, failed update, persistence corruption, and recovery procedures.
7. Test live media in QEMU/OVMF before any physical USB operation.
8. Maintain a clear distinction between volatile live mode and optional encrypted persistence.
9. Provide user-facing explanation of firmware boot menu and Secure Boot compatibility without changing firmware automatically.
10. Keep a traditional internal-disk installer out of the initial product scope; any future installed edition requires a separate owner decision and threat model.

## Owner approvals

Every physical USB write, firmware/boot-order change, internal-disk mount, partition change, format, installation, or recovery operation that writes data.

## Acceptance criteria

- Image integrity and provenance are independently verifiable.
- VM boot tests pass before physical-media tests.
- USB write instructions identify exact target and data-loss effect.
- No internal installation or disk erase path exists in the initial live product.
- Owner can exit without writing to any device.
