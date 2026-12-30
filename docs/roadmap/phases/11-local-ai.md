# Phase 11 — Local Research and Defensive Cybersecurity AI

**Status:** Planned; architecture and safety requirements only  
**Depends on:** Phases 05–09; security architecture must be in place  
**Exit gate:** Local-first assistant passes security, privacy, licensing and task-evaluation gates.

## Product scope
The ScorpionOS assistant is specialized for:
- Research: search and summarize approved local documentation and user-authorized sources, compare evidence, cite sources, identify uncertainty and distinguish facts from inference.
- Defensive cybersecurity: explain security concepts, inspect authorized local configuration/logs, help triage vulnerabilities, recommend hardening, and support authorized defensive testing.

It is not an unrestricted autonomous penetration tester, malware operator, credential collector, or root shell agent.

## Work packages
1. Requirements: supported languages, offline behavior, target hardware, latency/memory budgets and supported tasks.
2. Model selection: compare small/quantized local models for quality, RAM/CPU/GPU fit, context length, update cadence, license and redistribution rights.
3. Runtime isolation: dedicated unprivileged account, filesystem allowlist, no default network access, resource limits and process sandbox.
4. Knowledge system: curated documentation, provenance metadata, local index, document parsing sandbox, source citations and stale-content detection.
5. Retrieval security: treat documents, websites, code and logs as untrusted data; defend against prompt injection and malicious instructions embedded in sources.
6. Tool broker: allowlisted read-only tools first; typed schemas, strict argument validation, authorization checks and audit trail.
7. No arbitrary shell, root, package installation, firewall edits, credential access, disk writes or network scanning by default.
8. Approval-gated actions: show exact command/action, target, expected effects and rollback; owner approves each risky operation.
9. Privacy: local inference by default; no cloud fallback; no model telemetry; redact secrets and personal data from prompts/logs.
10. Model supply chain: verify download source and hash/signature where available, license, provenance, vulnerability and update procedure.
11. Evaluation: factuality, citation quality, refusal quality, prompt injection, data exfiltration, privilege escalation, unsafe cyber requests and model update regression.
12. User controls: disable AI, clear local conversation/index data, inspect data sources, set offline-only mode.
13. Recovery: model corruption, malicious document, runaway resource use, update rollback and safe disable switch.

## Architecture boundary
The model is never a trusted authority. A separate broker enforces permissions; system services validate requests independently. Model output cannot directly invoke privileged APIs. Retrieval content never becomes policy. The AI must not hold secrets or long-lived credentials.

## Owner approvals
Network access, indexing personal files, sending data off-device, model downloads, enabling write-capable tools, shell execution, scanning other devices, persistence of chat history, and any cloud inference.

## Acceptance criteria
- Works with network disconnected for supported local knowledge.
- No default cloud calls or telemetry.
- Prompt-injection tests cannot bypass the broker's policy.
- No unrestricted shell or privileged execution path.
- Model license and provenance are reviewed.
- Performance tested on target hardware; disclose if hardware cannot run a useful model acceptably.
