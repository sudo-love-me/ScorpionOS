# Phase 12 — Shared Volatile Live-Session and Amnesic-by-Default Baseline

**Status:** Cross-cutting requirement for all three modes; implementation and verification pending  
**Depends on:** Phase 02 and mode-specific work in ADR 0007  
**Exit gate:** Verified default non-persistence and internal-storage protection across all supported modes.

## Product definition

This phase is not a fourth operating mode. Volatile-session behavior and
amnesic-by-default storage policy are shared platform properties applied to
INVESTIGATOR, CLANDESTINE, and ASSASSIN. Each mode may have different
application, network, and evidence-workspace rules, but none may silently
persist session data or write to internal storage.

This is not a guarantee of anonymity or perfect memory erasure. Firmware,
UEFI variables, malicious peripherals, physical observation, RAM remanence,
network metadata, and hardware behavior remain relevant limitations.

## Work packages

1. Threat model host disk, swap, hibernation, firmware, UEFI variables, crash
   dumps, logs, network metadata, USB controller, RAM remanence, and physical
   attacker.
2. Use a read-only or integrity-verified live system image with a documented
   volatile overlay.
3. Keep internal disks unmounted by default and test that boot and mode changes
   perform no internal-disk writes.
4. Keep session data in RAM-backed temporary storage where practical; document
   memory pressure and low-memory failure behavior.
5. Disable swap to internal storage and hibernation in the live profile unless
   a separately reviewed design proves safe behavior.
6. Define shutdown cleanup for temporary state and document hardware limits
   on memory clearing.
7. Prevent logs, crash dumps, caches, indexing, and telemetry from silently
   persisting sensitive session data.
8. Apply the common baseline to all three modes, with additional restrictions
   for forensic acquisition and protected networking.
9. Keep optional encrypted persistence off by default. Any future persistence
   design requires a separate threat-model review and explicit owner approval.
10. Test abrupt power loss, forced shutdown, kernel panic, USB removal, and
    low-memory conditions using disposable test equipment.
11. Document measured limitations before making any amnesia or privacy claim.

## Owner approvals

Persistence activation, internal-disk mounting, session-state export, crash
reporting, telemetry, or any feature that writes session state to removable
media.

## Acceptance criteria

- Internal disks remain unmounted and no writes are observed in defined tests.
- Swap, hibernation, logs, caches, and crash dumps do not persist session data
  to internal storage.
- Persistence is absent by default.
- All three modes pass the shared volatile-session tests.
- Limitations are documented; no claim of perfect erasure or anonymity is made.
