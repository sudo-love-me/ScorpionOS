# Phase 12 — Amnesic Live Mode and Encrypted Persistence

**Status:** Owner-approved primary product capability; implementation not started  
**Depends on:** Phases 02–07 and 13  
**Exit gate:** Independently tested live session that avoids host storage writes by default, enforces Tor routing for supported traffic, and documents limitations.

## Product definition

ScorpionOS is primarily an amnesic live operating system booted from removable media. It aims to keep session state volatile and avoid writing to the host computer's internal storage. This is not a guarantee of anonymity or zero forensic traces.

## Work packages

1. Threat model host disk, swap, hibernation, firmware, UEFI variables, crash dumps, logs, network metadata, USB controller, RAM remanence, malicious peripherals, and physical attackers.
2. Build a read-only or integrity-verified live image with a volatile writable overlay.
3. Do not auto-mount internal disks; enforce a block-device deny policy and test for writes.
4. Keep session data in RAM-backed temporary storage; no internal swap or hibernation.
5. Prevent persistent logs, crash dumps, caches, indexes, and diagnostic bundles from reaching host storage.
6. Implement shutdown cleanup and memory-clearing measures with explicit hardware limitations.
7. Enforce Tor-first routing before ordinary user applications start; protected traffic is blocked if Tor is unavailable.
8. Test DNS, IPv4, IPv6, UDP, captive portal, bridges, time sync, local network, and app bypass behavior.
9. Define optional encrypted persistence as a separate, off-by-default feature with feature-specific selection and clear status.
10. Test abrupt power loss, forced shutdown, kernel panic, USB removal, low-memory conditions, and persistence corruption.
11. Perform forensic validation on disposable test devices and seek independent review before public claims.
12. Keep persistent and amnesic modes clearly distinguishable in boot/session UI.

## Owner approvals

Enabling persistence, mounting internal disks, routing exceptions, MAC randomization exceptions, crash reporting, or any feature that writes session state to removable media.

## Acceptance criteria

- Internal disk remains unmounted and no writes are observed in defined test cases.
- Swap, hibernation, logs, caches, and crash dumps do not persist to host storage.
- Protected traffic is Tor-routed or blocked; leaks are tested.
- Persistence is absent by default and opt-in only.
- Privacy claims include limitations and independent test evidence.
