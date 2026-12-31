# ADR 0007 — Three-Mode ScorpionOS Product Architecture

- **Status:** Accepted product and architecture direction; implementation not started
- **Date:** 2026-12-31
- **Decision owner:** Project owner
- **Related decisions:** [ADR 0005 — Tails-Inspired Privacy-First Live Operating System](0005-tails-inspired-live-privacy-architecture.md); [ADR 0006 — Debian Live Image Builder Selection](0006-debian-live-image-builder-selection.md)
- **Scope:** Product identity, boot-mode boundaries, security policy, and implementation sequencing

## Context

The owner has selected three distinct operating modes rather than a single undifferentiated live desktop. The modes must make the intended operating posture clear at boot while preserving ScorpionOS's Debian live-first, amnesic-by-default, privacy-focused foundation. The names are product names, not claims of invulnerability, invisibility, or permission to conduct unauthorized activity.

The modes share an initial Debian live image and supported upstream Linux kernel. Separate boot entries and profile configuration do not create kernel-level isolation. The implementation must not represent them as independent security domains against a compromised kernel, firmware, or privileged base service.

## Decision

ScorpionOS will provide three separately selectable boot modes:

1. **INVESTIGATOR — Forensics.** A forensic-workstation profile for authorized digital evidence acquisition, preservation, examination, and reporting.
2. **CLANDESTINE — Privacy.** A privacy-focused profile emphasizing Tor-protected supported network activity, fail-closed network policy, data minimization, and volatile sessions.
3. **ASSASSIN — Hybrid.** A controlled combination of forensic capability and privacy-protected research workflows, with explicit separation between forensic tools and network-enabled privacy applications.

The mode names and high-level descriptions are part of ScorpionOS's product identity. All modes remain subject to the common security baseline: least privilege, no automatic internal-drive mounting, volatile session by default, no silent network fallback, authenticated software sources, explicit user-visible security state, and honest limitation disclosure.

## Mode requirements and boundaries

### INVESTIGATOR — Forensics

- Prioritize evidence integrity, provenance, repeatability, and chain-of-custody records.
- Provide curated acquisition, filesystem, artifact, hashing, recovery, and reporting tools for authorized investigations.
- Prefer read-only source access. A software read-only flag is not equivalent to a validated hardware write blocker; recommend a hardware write blocker for evidence acquisition where appropriate.
- Require explicit target-device identification and preflight before any acquisition or write-capable operation.
- Keep network access disabled by default during evidence acquisition. Any network-enabled research must be a separate, explicit workflow.
- Separate evidence sources, working copies, and exports; record hashes and verification results.
- Never claim that a live OS alone guarantees forensic soundness or admissibility.

### CLANDESTINE — Privacy

- Prioritize privacy-preserving browsing and supported network activity.
- Route supported protected application traffic through Tor or block it; prevent direct-network fallback and test DNS, IPv4, IPv6, UDP, startup, reconnect, and bypass cases.
- Clearly distinguish Tor-protected applications from applications that are not routed through Tor.
- Use minimal services, volatile session state, no automatic internal-drive mounting, and no persistence by default.
- Treat MAC randomization as a limited local-network privacy measure, not anonymity.
- Explain that Tor does not remove file metadata, prevent account identification, eliminate browser fingerprinting, or defeat all traffic correlation and endpoint compromise.

### ASSASSIN — Hybrid

- Combine selected forensic capabilities with privacy-protected research, not unrestricted connectivity for every tool.
- Forensic acquisition and evidence-processing tools are network-denied by default.
- Network-enabled research applications use the approved privacy network path and fail closed if protection is unavailable.
- Restrict exchange between evidence workspaces and network-facing applications. Use explicit, auditable import/export steps and integrity checks.
- Keep persistence off by default and require explicit activation for any future supported persistence.
- Do not treat the mode as a mechanism for covert intrusion, evasion of lawful controls, or unauthorized targeting. It is a defensive hybrid workflow.

## Shared boot and isolation model

The first implementation may use one ISO with three separately configured boot entries and mode-specific service, application, storage, and firewall policies. Each boot entry must select a validated profile; it must not rely on a desktop toggle to enforce privileged security policy.

All three modes initially share the same Debian base, Linux kernel, initramfs and privileged foundation. Boot-entry separation is configuration separation, not a kernel security boundary. Stronger isolation (for example, separate VMs, namespaces, or dedicated services) must be threat-modelled and tested before any security claim is made. A compromised shared kernel or privileged service can affect all modes.

Mode selection must fail safely: an unknown, malformed, or partially applied profile must not silently start with weaker default policy. Boot logs and status indicators must identify the active profile without recording sensitive user activity.

## Implementation sequence

1. Complete and review the existing Debian live-build foundation: current guarded ISO build, provenance, second-build comparison, and conclusive QEMU/OVMF UEFI boot.
2. Define shared threat model, trust boundaries, common baseline, and mode-specific requirements.
3. Implement boot menu and immutable profile selection with fail-closed profile validation.
4. Implement common volatile-storage and no-automatic-internal-drive policy.
5. Implement Investigator evidence workflow and read-only/write-blocker safeguards.
6. Implement Clandestine Tor enforcement and network leak tests.
7. Implement Assassin network separation, controlled evidence exchange, and cross-boundary tests.
8. Add curated applications only after provenance, license, isolation, privilege, and maintenance review.
9. Conduct independent security review and publish measured limitations before any public privacy or forensic assurance claims.

Do not begin mode-specific runtime implementation until the current base image passes its build and UEFI verification gates. Documentation and threat-model planning may proceed in parallel.

## Consequences

### Benefits

- Gives users three explicit workflows with distinct expectations.
- Avoids conflating forensic evidence integrity with privacy-network behavior.
- Makes the hybrid mode's cross-boundary risks visible and testable.
- Supports staged implementation on a common Debian live foundation.

### Costs and risks

- Three profiles increase configuration, testing, maintenance, and documentation scope.
- A shared kernel and privileged base remain a common failure domain.
- Tor integration can reduce compatibility and must fail closed.
- Forensic acquisition requires careful device identification, write protection, hashing, and evidence handling.
- Poorly designed hybrid workflows can contaminate evidence or leak network identity; Assassin therefore needs the strongest cross-boundary testing.

## Acceptance and verification

The mode architecture is not implemented merely because boot entries or menu labels exist. Before a mode can be called functional, its profile, service set, application allowlist, storage policy, firewall policy, failure behavior, and user-visible state must be tested.

Required evidence includes:
- Profile parsing and selection tests, including malformed and unknown profile inputs.
- Tests proving each mode activates only its approved services and applications.
- Internal-drive non-mount/non-write tests and volatile-session tests.
- Investigator source-write prevention, acquisition hash verification, and chain-of-custody workflow tests.
- Clandestine Tor-unavailable, DNS, IPv4, IPv6, UDP, startup, reconnect, and application-bypass tests.
- Assassin forensic-tool network-denial, privacy-app routing, evidence import/export integrity, and cross-boundary tests.
- Shared-kernel limitation and threat-model documentation.
- Accessibility and usability review of boot-mode choice and active-mode indicators.

## Approval record

The project owner selected and approved the three-mode product direction on 2026-12-31. This accepts the product architecture direction only. It does not approve physical USB writes, firmware changes, internal-disk operations, persistence activation, release publication, or any untested security claim.
