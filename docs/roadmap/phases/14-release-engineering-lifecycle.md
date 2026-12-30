# Phase 14 — Release Engineering, Updates and Lifecycle

**Status:** Planned  
**Depends on:** Phases 01–13  
**Exit gate:** Signed, traceable live release and safe update/rollback process.

## Work packages

1. Release channels: development, alpha, beta, release candidate, and stable.
2. Reproducible image build policy and provenance attestations.
3. SBOM, dependency/license inventory, security advisories, and known-issues publication.
4. Signing keys: offline or hardware-backed custody, role separation, rotation, and revocation.
5. Signed repository metadata, package verification, and live image integrity checks.
6. Safe update model for immutable/live image and optional persistence; no silent change to user data.
7. Rollback and recovery for failed image updates and persistence schema changes.
8. Update scheduling, bandwidth controls, metered-network behavior, and user notification.
9. Debian base lifecycle and security support monitoring.
10. Security response: intake, triage, patch, disclosure, and emergency release.
11. Release notes, upgrade guides, limitations, and recovery documentation.

## Owner approvals

Release signing key creation/rotation, automatic updates, update rollback policy, telemetry, persistence migration, and release promotion to stable.

## Acceptance criteria

- Release artifacts are signed and independently verifiable.
- SBOM and provenance accompany releases.
- Failed updates recover without corrupting live media or persistence in defined scenarios.
- Security support and incident response policy is public.
- Amnesia and Tor claims have current test evidence.
