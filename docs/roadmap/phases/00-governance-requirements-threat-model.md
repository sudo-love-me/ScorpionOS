# Phase 00 — Governance, Requirements and Threat Model

**Status:** In progress / baseline documentation exists  
**Depends on:** Project owner charter  
**Exit gate:** Approved product requirements, threat model, risk register, and decision process.

## Objectives
- Define target users, supported hardware, non-goals, and success measures.
- Maintain a risk register and owner decision log.
- Establish security, privacy, accessibility, and reliability requirements.
- Distinguish production OS from experimental kernel and special-purpose live modes.

## Work packages
1. Product charter: vision, target audience, supported device classes, supported languages, support model.
2. Requirements catalogue: boot, login, users, storage, networking, graphics, audio, input, power, applications, updates, recovery, accessibility, privacy.
3. Threat model: physical attacker, malicious USB/peripheral, compromised app, malicious package/update, network attacker, local unprivileged user, supply-chain compromise, stolen device, malicious document/prompt injection.
4. Trust boundaries: firmware, bootloader, kernel, system services, desktop session, applications, AI broker, model/runtime, network, removable media.
5. Risk register: likelihood, impact, mitigation, residual risk, owner approval.
6. Decision records: options, trade-offs, selected option, rationale, reversibility.
7. Release criteria and vulnerability disclosure process.

## Owner approvals
- Product scope and non-goals.
- Default telemetry policy (recommendation: no telemetry by default).
- Threat assumptions and acceptable residual risks.
- Whether any proprietary codecs, firmware, or third-party services may be included.

## Deliverables
- Product requirements document.
- Threat model and data-flow diagrams.
- Risk register and decision log.
- Support policy and initial hardware matrix.

## Acceptance criteria
- Every privileged subsystem has an identified trust boundary and owner.
- No feature is labeled secure/private/anonymous without a testable claim and stated limitations.
- Risky operations have an approval and rollback procedure.
- The three operational modes and their shared amnesic-by-default live-session baseline are represented in the threat model from the beginning.
