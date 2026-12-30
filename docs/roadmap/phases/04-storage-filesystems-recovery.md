# Phase 04 — Volatile Storage, Persistence and Recovery

**Status:** Planned — privacy critical  
**Depends on:** Phases 02–03  
**Exit gate:** No-host-write behavior measured; optional encrypted persistence design reviewed and recoverable.

## Work packages

1. Define the immutable/verified live system image and volatile writable overlay.
2. Ensure internal disks are not mounted automatically; enforce no-write behavior in the amnesic profile.
3. Prevent session data from reaching internal swap, hibernation, logs, crash dumps, caches, indexes, or other host storage.
4. Evaluate RAM-backed temporary storage and memory pressure behavior on target hardware.
5. Define shutdown cleanup and memory-clearing measures, documenting hardware and cold-boot limitations.
6. Design optional encrypted persistence with feature-scoped storage, explicit activation, clear user-visible state, and no persistence by default.
7. Define recovery key/passphrase handling without embedding secrets in images or repositories.
8. Test abrupt power loss, kernel panic, USB removal, low memory, corrupted persistence, lost passphrase, and recovery.
9. Document that snapshots are not backups and secure deletion on SSD/flash cannot be guaranteed.
10. Evaluate filesystem choices only for the persistence partition and image needs; avoid unnecessary writable host filesystem complexity.

## Owner approvals

Enabling persistence, mounting internal disks, writing any storage device, changing persistence features, or destructive recovery operations.

## Acceptance criteria

- Internal storage remains unmounted and has no writes in defined tests.
- Swap/hibernation/log/cache/crash behavior is verified not to persist on host storage.
- Session state is volatile by default.
- Persistence is off by default, encrypted, feature-scoped, and has a tested recovery procedure before release.
- Privacy limitations and memory-remanence limits are documented.
