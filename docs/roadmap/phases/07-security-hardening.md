# Phase 07 — Security Architecture and Hardening

**Status:** Planned  
**Depends on:** Phases 03–06  
**Exit gate:** Reviewed Debian live security baseline with test evidence and recovery procedures.

## Work packages

1. AppArmor policy design using Debian's supported AppArmor packages and
   kernel integration. Verify loaded profiles and enforcement state on the
   built image; do not infer enforcement from package presence.
2. Secure Boot chain, signed kernels/modules, boot integrity, and measured-boot
   capability assessment.
3. Least privilege, sudo/polkit policy, service hardening, capabilities,
   namespaces, seccomp, and cgroups.
4. Application isolation using supported sandbox and portal mechanisms only
   after their actual inclusion and configuration are verified.
5. Default-deny firewall and mode-specific network isolation; test DNS, IPv4,
   IPv6, UDP, startup, reconnect, and application-bypass behavior.
6. Fail closed when Tor or any required protected-network enforcement path is
   unavailable; do not silently fall back to direct networking.
7. Volatile-session, no-automatic-internal-disk, and evidence-workspace
   boundaries with explicit negative tests.
8. Kernel hardening options chosen against hardware and compatibility evidence.
9. Authenticated updates, pinned build inputs, repository signature
   verification, rollback protections, and key rotation.
10. Vulnerability intake, severity triage, patch planning, incident response,
    and security advisories.
11. Fuzz parsers, file handlers, IPC boundaries, profile configuration, and
    privileged service interfaces.
12. Threat-led penetration tests and independent review before release.

## Owner approvals

Any security-control reduction, broad sandbox exception, unsigned kernel or
module, key replacement, external telemetry, or change that permits internal
storage writes requires explicit approval.

## Acceptance criteria

- AppArmor profiles and enforcement state are verified on the target image;
  no enforcement claim is made until evidence exists.
- No critical/high unresolved findings remain without a written risk
  acceptance.
- Privileged APIs validate authorization and all input.
- Protected networking fails closed under tested failure conditions.
- Internal storage remains untouched by default.
- Update signature and rollback tests pass.
- Incident and recovery procedures are rehearsed.
