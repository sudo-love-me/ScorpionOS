# Phase 07 — Security Architecture and Hardening

**Status:** Planned — privacy and security critical  
**Depends on:** Phases 03–06  
**Exit gate:** Threat-reviewed security baseline with evidence for amnesia, Tor enforcement, persistence, and supply-chain controls.

## Work packages

1. Define a formal threat model for live use, physical access, malicious hosts/peripherals, network observers, firmware, memory remanence, and supply-chain compromise.
2. Apply least privilege, service hardening, capabilities, namespaces, seccomp, cgroups, and application sandboxing.
3. Establish Secure Boot support, signed boot components, integrity checks, and recovery behavior.
4. Enforce the no-internal-write policy: no automatic mounts, internal swap, hibernation, logs, crash dumps, caches, or indexing.
5. Define RAM-backed session storage and shutdown cleanup; document limitations of memory clearing.
6. Enforce Tor routing and fail-closed network behavior, including DNS and IPv6.
7. Protect persistence using encryption, feature-scoped storage, explicit activation, and recovery design.
8. Verify package and update signatures, repository trust, rollback protections, and key rotation.
9. Review sandboxing and isolation for dual-use cybersecurity tools and malware-analysis workflows.
10. Establish vulnerability intake, severity triage, patch SLAs, incident response, and security advisories.
11. Fuzz parsers, image/persistence metadata, IPC boundaries, and privileged service interfaces.
12. Conduct threat-led testing and independent review before public privacy claims.

## Owner approvals

Any security-control reduction, direct-network exception, internal-disk mount, persistence activation, unsigned component, key replacement, telemetry, or broad sandbox exception.

## Acceptance criteria

- No critical/high unresolved findings without documented owner risk acceptance.
- Internal-drive no-write behavior is measured in defined tests.
- Tor fail-closed and leak tests pass.
- Persistence is disabled by default and encryption/recovery behavior is tested.
- Privileged APIs validate authorization and inputs independently.
- Public claims are limited to measured and reviewed behavior.
