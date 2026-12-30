# Phase 05 — Core System Services and Device Management

**Status:** Planned  
**Depends on:** Phases 02–04  
**Exit gate:** Stable, minimal service lifecycle that preserves amnesia and network enforcement.

## Work packages

1. Define systemd unit policy, boot targets, service dependencies, restart behavior and resource controls.
2. User/session lifecycle, PAM integration, privilege escalation, and guest-session defaults.
3. D-Bus and IPC boundaries; validate caller identity and payloads.
4. Device discovery and permissions using udev/system facilities.
5. Time synchronization and locale behavior with explicit network policy.
6. Logging/journaling with volatile storage, minimal retention, redaction, and no secrets/PII.
7. Power management, battery health, suspend/resume, thermal and performance profiles; prevent suspend/hibernation from persisting session data to internal storage.
8. Crash reporting disabled by default; no automatic diagnostic uploads.
9. Rust-owned daemons only where they provide a clear advantage; no custom PID 1.
10. Ensure services cannot weaken Tor routing or mount host storage without authorization.

## Owner approvals

Remote administration, automatic crash uploads, background collection, always-on daemons, internal storage access, and new privileged service permissions.

## Acceptance criteria

- Services run with least privilege and resource limits where appropriate.
- Service failure does not unnecessarily compromise boot or unrelated services.
- Logs remain volatile and contain no credentials, private keys, tokens, or sensitive user content.
- Storage and network policy cannot be bypassed by ordinary desktop applications.
