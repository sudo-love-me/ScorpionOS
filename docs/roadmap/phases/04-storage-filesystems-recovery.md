# Phase 04 — Live Storage, Filesystems and Recovery

**Status:** Planned  
**Depends on:** Phases 02–03  
**Exit gate:** Verified volatile-session storage and safe evidence-media handling.

## Work packages

1. Define the live image's read-only base and volatile overlay behavior.
2. Keep session state in RAM-backed storage by default; document memory
   pressure and low-memory failure behavior.
3. Do not automatically mount, unlock, partition, format, or write to internal
   disks. Device discovery must be read-only and must not imply authorization.
4. Separate source evidence, working copies, and exports; require explicit
   device identification and preflight before any later acquisition workflow.
5. Prefer read-only source access. A software read-only flag is not equivalent
   to a validated hardware write blocker; recommend a hardware write blocker
   for evidence acquisition where appropriate.
6. Define encrypted removable-media handling only as a separate explicit
   workflow; do not enable persistence by default.
7. Document shutdown cleanup and the limits of memory clearing, SSD deletion,
   flash-media deletion, and firmware-level traces.
8. Test disk-full, low-memory, abrupt power loss, filesystem errors, USB removal,
   and recovery behavior using disposable test media only.
9. Keep installation partitioning, LUKS2 installed-system setup, snapshots,
   rollback, and internal-disk recovery out of the initial live-only scope.

## Owner approvals

Any physical-disk write, internal-disk mount, partition change, formatting,
persistence activation, or destructive recovery operation.

## Acceptance criteria

- Live base and volatile overlay behavior are documented and tested.
- Internal disks are not auto-mounted or modified in the defined test cases.
- Source media, working copies, and exports are clearly distinguished.
- Evidence hashes and custody records can be independently verified.
- Persistence remains absent by default.
- No claim of perfect erasure or forensic soundness is made.
