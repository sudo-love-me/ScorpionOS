# Phase 05 — Core System Services and Device Management

**Status:** Planned  
**Depends on:** Phases 02–04  
**Exit gate:** Stable service lifecycle and least-privilege system integration.

## Work packages
1. Define systemd unit policy, boot targets, service dependencies, restart behavior and resource controls.
2. User and group lifecycle, login sessions, PAM integration and privilege escalation policy.
3. D-Bus and IPC service boundaries; validate caller identity and message payloads.
4. Device discovery and permissions using udev/system facilities.
5. Time synchronization, locale, timezone, hostname and resolver integration.
6. Logging/journaling with retention limits, redaction, permissions and no secrets/PII.
7. Power management, battery health reporting, suspend/resume, thermal and performance profiles.
8. Crash reporting policy, diagnostic bundles and safe-mode boot.
9. Rust-owned daemons only where they provide a clear advantage; no custom PID 1 or replacement of mature components.

## Owner approvals
Remote administration, automatic crash uploads, background collection, always-on daemons, and new privileged service permissions.

## Acceptance criteria
- Services run with least privilege and resource limits where appropriate.
- Service failure does not unnecessarily compromise boot or unrelated services.
- Logs contain useful diagnostics without credentials, private keys, tokens or sensitive user content.
