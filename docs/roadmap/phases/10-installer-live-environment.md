# Phase 10 — Live Environment (Installer Out of Scope)

**Status:** Installer explicitly out of scope for the initial product  
**Depends on:** Phase 02 and the shared live-session baseline  
**Exit gate:** Safe, validated live boot and session behavior without internal-disk installation.

## Scope

This phase covers the bootable live environment only. It does not authorize or
plan an installer, Windows migration, internal-disk partitioning, formatting,
or installation workflow. Any future installer proposal requires a separate
product decision, threat model, safety design, recovery plan, and explicit
project-owner approval.

## Work packages

1. Complete live-image boot and hardware compatibility diagnostics.
2. Validate the selected live mode before starting user applications.
3. Enforce no automatic internal-disk mounting or writes.
4. Validate volatile session storage, shutdown behavior, and persistence-off
   default.
5. Provide clear user-visible mode and security-state indicators.
6. Test interrupted boot, missing live media, corrupted image, low memory,
   and graceful shutdown.
7. Document recovery and safe exit behavior without modifying internal disks.

## Acceptance criteria

- The live image boots in the supported UEFI VM test environment.
- No installer or disk-writing utility is included in the initial live image.
- Internal disks remain unmounted and unchanged in defined tests.
- Mode selection fails closed on invalid or incomplete configuration.
- The user can shut down or exit without changing internal storage.

## Explicitly excluded

- Installer UI or backend.
- Windows removal, migration, or replacement.
- Automatic or guided partitioning and formatting.
- Internal-disk installation, bootloader writes, or encryption migration.
- Any physical-disk modification.
