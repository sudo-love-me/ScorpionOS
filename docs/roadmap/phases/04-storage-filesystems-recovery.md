# Phase 04 — Storage, Filesystems and Recovery

**Status:** Planned  
**Depends on:** Phases 02–03  
**Exit gate:** Safe storage layout, encryption, backup, restore and rollback demonstrated.

## Work packages
1. Evaluate Btrfs versus ext4 for desktop reliability, snapshots, rollback, repairability, performance and support burden.
2. Define GPT/EFI System Partition, root, home/data and swap policy; account for hibernation and memory pressure.
3. Configure LUKS2 encryption and keyslots; recovery key generation, display, storage and verification workflow.
4. Define TPM-assisted unlock only as an optional, threat-reviewed convenience; retain a tested independent recovery method.
5. Decide swap encryption and hibernation behavior.
6. Configure snapshots/rollback if selected; snapshots are not backups.
7. Implement backup guidance and a restore utility with dry-run and explicit target selection.
8. Test disk-full, filesystem errors, interrupted update, lost passphrase, failed boot, corrupted metadata and restore.
9. Establish secure deletion limitations for SSDs and flash media; do not promise perfect erasure.

## Owner approvals
Partitioning, formatting, encryption migration, TPM binding, recovery-key storage, backup destinations and destructive recovery operations.

## Acceptance criteria
- Encryption verified at rest.
- Recovery key can unlock the system in a documented test.
- Backup restore test passes on separate test media.
- Snapshot rollback and backup restore are clearly distinguished.
- Installer never guesses a target disk.
