# Phase 07 — Security Architecture and Hardening

**Status:** Planned  
**Depends on:** Phases 03–06  
**Exit gate:** Reviewed security baseline with test evidence and recovery procedures.

## Work packages
1. SELinux enforcing policy, audit review and targeted policy authoring; no broad disablement to hide denials.
2. Secure Boot chain, signed kernels/modules, boot integrity and measured boot capability assessment.
3. LUKS2 at-rest encryption, secret handling and recovery-key protection.
4. Least privilege, sudo/polkit policy, service hardening, capabilities, namespaces, seccomp and cgroups.
5. Application isolation via Flatpak portals and other supported sandbox mechanisms.
6. Firewall, network isolation, DNS leak and exposed-service review.
7. Kernel hardening options chosen against hardware and compatibility evidence.
8. Secure update verification, rollback protections and key rotation.
9. Vulnerability intake, severity triage, patch SLAs, incident response and security advisories.
10. Fuzz parsers, file handlers, IPC boundaries, installer inputs and privileged service interfaces.
11. Threat-led penetration tests and independent review before stable release.

## Owner approvals
Any security control reduction, SELinux permissive/disabled mode, broad sandbox exception, unsigned kernel/module, key replacement, or external telemetry.

## Acceptance criteria
- SELinux enforcing in release profile with no unexplained high-risk denials.
- No critical/high unresolved findings without a written risk acceptance.
- Privileged APIs validate authorization and all input.
- Update signature and rollback tests pass.
- Incident and recovery procedures are rehearsed.
