# Phase 10 — Installer, Live Environment and Migration

**Status:** Planned  
**Depends on:** Phases 02–09  
**Exit gate:** Installer safely installs, verifies, recovers and never silently destroys data.

## Work packages
1. Build live environment and hardware compatibility diagnostics.
2. Installer preflight: UEFI mode, disk health, available space, encryption status, power and network.
3. Display exact disk identity, capacity, partition table and proposed changes before any write.
4. Explicit target selection; no inferred target, no auto-erase, no hidden destructive default.
5. Install modes: alongside, manual partitioning and replace disk only where supported and clearly explained.
6. LUKS2 encryption, recovery key, user creation and secure boot integration.
7. Bootloader installation, boot entry management and fallback/recovery.
8. Migration/import tools that copy only selected data and do not silently import credentials.
9. Interrupted install recovery, disk-full handling, verification and rollback.
10. Windows removal workflow only after owner approval, verified backup restore, Windows recovery media and recovery-key checks.
11. Post-install health checks and first-boot onboarding.

## Owner approvals
Every physical-disk write, partition change, format, Windows removal, bootloader change and encryption choice.

## Acceptance criteria
- Installer tested in VM and on disposable test media before target hardware.
- Target disk identity is shown and confirmed immediately before writes.
- Destructive actions require a separate explicit confirmation.
- Power loss/interruption recovery is tested.
- Owner can decline and exit without changes.
