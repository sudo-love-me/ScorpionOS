# Phase 12 — Amnesiac USB Mode

**Status:** Future planned capability  
**Depends on:** Phases 02–07, 10 and 13  
**Exit gate:** Verified live session that avoids internal storage writes by default, with limitations clearly documented.

## Product definition
A separate boot profile that runs from USB and aims to leave no session data on the host's internal storage. This is a privacy-oriented operating mode, not a guarantee of anonymity or protection against compromised firmware, malicious peripherals, physical observation, memory attacks, or network-level identification.

## Work packages
1. Threat model: host disk, swap, hibernation, firmware, UEFI variables, crash dumps, logs, network metadata, USB controller, RAM remanence and physical attacker.
2. Read-only live image design with immutable or verified system image.
3. Internal disks not mounted automatically; explicit block-device deny policy and tests that verify no writes.
4. Session data in RAM-backed temporary storage; avoid swap to internal disk.
5. Shutdown cleanup and memory-clearing strategy, documenting hardware limitations.
6. Disable persistent logs, crash dumps and indexing that could write to host storage.
7. Network profile design: no forced anonymity claim; decide whether Tor routing is a supported mode and define fail-closed behavior if adopted.
8. DNS, IPv6, captive portal, time sync, proxy and leak testing.
9. MAC randomization and peripheral privacy controls with compatibility disclosures.
10. Optional encrypted persistence as a separate, off-by-default feature with a clear threat-model warning.
11. Verify behavior under abrupt power loss, forced shutdown, kernel panic, USB removal and low-memory conditions.
12. Forensic validation on test devices and independent review before public claims.
13. Separate Amnesiac release image and clear boot menu distinction from normal installed ScorpionOS.

## Owner approvals
Enabling persistence, mounting internal disks, routing all traffic through Tor/VPN, MAC randomization exceptions, crash reporting, or any feature that writes session state to removable media.

## Acceptance criteria
- Internal disk remains unmounted and no writes are observed in defined test cases.
- Swap, hibernation, logs, caches and crash dumps do not persist to host storage.
- Network routing and leak behavior are measured and documented.
- Persistence is absent by default and opt-in only.
- Privacy claims include known limitations and independent test evidence.
