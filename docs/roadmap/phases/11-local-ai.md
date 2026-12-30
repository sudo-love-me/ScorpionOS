# Phase 11 — Local Research and Defensive Cybersecurity AI

**Status:** Planned; architecture and safety requirements only  
**Depends on:** Phases 05–09; security architecture must be in place  
**Exit gate:** Local-first assistant passes security, privacy, licensing and task-evaluation gates.

## Product scope

The assistant supports research and defensive cybersecurity: explain security concepts, inspect authorized local configuration/logs, help triage vulnerabilities, recommend hardening, and support authorized defensive testing. It is not an unrestricted autonomous penetration tester, malware operator, credential collector, or root-shell agent.

## Work packages

1. Evaluate local models for quality, RAM/CPU/GPU fit, context, license, provenance, and update cadence.
2. Run under a dedicated unprivileged account with filesystem allowlist, no default network, resource limits, and sandbox.
3. Keep knowledge index and conversation data volatile by default; persistence requires explicit owner approval and user activation.
4. Treat documents, websites, code, and logs as untrusted data; defend against prompt injection.
5. Use typed, allowlisted read-only tools first; privileged services independently authorize and validate requests.
6. No arbitrary shell, root, package installation, firewall edits, credential access, disk writes, or network scanning by default.
7. Approval-gated actions show exact command/action, target, effects, and rollback.
8. Local inference by default; no cloud fallback, model telemetry, or secret/PII logging.
9. Verify model source, hashes/signatures where available, license, provenance, vulnerabilities, and update procedure.
10. Test factuality, citations, prompt injection, data exfiltration, privilege escalation, unsafe cyber requests, and regression.
11. Ensure AI cannot modify Tor enforcement, storage protections, persistence settings, or system trust policy.

## Owner approvals

Network access, indexing personal files, sending data off-device, model downloads, write-capable tools, shell execution, scanning devices, persistence of chat history, or cloud inference.

## Acceptance criteria

- Supported tasks work offline.
- No default cloud calls or telemetry.
- Prompt injection cannot bypass broker policy.
- No unrestricted shell or privileged execution path.
- Model license and provenance are reviewed.
- Performance and memory impact are measured on target hardware.
