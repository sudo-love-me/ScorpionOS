# ScorpionOS Three-Mode Product and Engineering Plan

**Status:** Approved product direction; planning baseline; implementation not started  
**Authority:** [ADR 0007 — Three-Mode ScorpionOS Product Architecture](../decisions/0007-three-mode-product-architecture.md)  
**Prerequisite:** Complete the Debian live-image build, reproducibility assessment, and QEMU/OVMF UEFI boot gates before runtime mode implementation.

## Product identity

ScorpionOS is a Debian-based, privacy-focused live operating system for authorized digital forensics and defensive cybersecurity work. Its product identity is expressed through three explicit boot modes:

| Boot mode | Primary purpose | Default operating posture |
|---|---|---|
| **INVESTIGATOR** | Digital forensics and evidence integrity | Network disabled during acquisition; read-only source handling; hashing and chain of custody |
| **CLANDESTINE** | Privacy-focused computing and research | Tor-protected supported traffic or blocked; minimal services; volatile session |
| **ASSASSIN** | Hybrid forensic and privacy workflow | Forensic tools network-denied by default; privacy apps use approved protected route; controlled evidence exchange |

These are workflow profiles, not three separate kernels. Initial profiles share a Debian base, kernel, initramfs, and privileged foundation. That shared base is a common security failure domain.

## Common platform baseline

All modes inherit the common baseline:
- Debian Stable amd64 and supported upstream Linux kernel.
- Established UEFI boot chain; no custom kernel or bootloader in the initial product.
- No automatic mounting of internal storage.
- Volatile session and persistence disabled by default.
- Least privilege and authenticated package sources.
- Privileged, fail-closed network enforcement where network protection is required.
- No telemetry by default and no sensitive activity in logs.
- Clear active-mode indicator and plain-language warnings.
- No claim of perfect anonymity, guaranteed amnesia, or forensic admissibility.

## Mode specifications

### INVESTIGATOR

**Objective:** Preserve and examine digital evidence in authorized investigations.

**Planned capabilities:** Evidence acquisition, write-protection guidance, filesystem and artifact examination, file recovery, hashing, metadata inspection, case notes, chain-of-custody records, and integrity-checked exports.

**Default restrictions:** Network disabled during acquisition; source media read-only; no automatic internal-drive access; no write operation without explicit target confirmation and preflight.

**Critical controls:** Prefer validated hardware write blockers for source acquisition. Preserve originals, work from verified copies where possible, record tool versions and hashes, and distinguish software read-only settings from physical write protection.

### CLANDESTINE

**Objective:** Reduce routine network and session exposure for privacy-focused use.

**Planned capabilities:** Tor Browser and other individually reviewed applications routed through a protected Tor path; firewall enforcement; DNS and IPv6 leak protection; optional bridge support after threat review; volatile session and privacy status display.

**Default restrictions:** Protected traffic is blocked until Tor policy is active; no direct fallback; no automatic internal-drive mounting; no persistence by default.

**Critical controls:** Application-by-application routing validation. Tor does not anonymize every application or file and does not defeat account identity, fingerprinting, endpoint compromise, or all traffic correlation. MAC randomization is a limited local-network measure only.

### ASSASSIN

**Objective:** Support a controlled workflow combining evidence examination and privacy-protected research.

**Planned capabilities:** Selected Investigator tools plus approved privacy applications, separate workspaces, explicit import/export, evidence hashing, and visible network-policy status.

**Default restrictions:** Forensic acquisition and evidence-processing tools are denied network access by default. Only explicitly approved research applications receive the protected network route. No direct-network fallback.

**Critical controls:** No automatic sharing of clipboard, mounts, or files between evidence and network-facing contexts. Imports are treated as untrusted, scanned or inspected as appropriate, hashed, and recorded. Exports require explicit user action. A shared kernel remains a common failure domain; use stronger isolation only where validated.

## Architecture work packages

| Work package | Deliverable | Exit criteria |
|---|---|---|
| WP-00 Foundation gate | Verified Debian live ISO | Guarded build evidence, provenance, two-build comparison, successful QEMU/OVMF UEFI boot |
| WP-01 Threat model | Shared and per-mode threat models | Assets, adversaries, trust boundaries, assumptions, abuse cases, residual risks reviewed |
| WP-02 Profile contract | Machine-readable mode schema and boot-entry design | Strict allowlist, schema/version validation, unknown profile fails closed |
| WP-03 Common base | Shared services, storage policy, logging, status | Minimal services; no internal-drive auto-mount; volatile default; non-PII logs |
| WP-04 Investigator | Forensic package profile and evidence workflow | Source-write protections, hash verification, chain-of-custody and export tests |
| WP-05 Clandestine | Tor and firewall profile | Fail-closed routing and DNS/IPv4/IPv6/UDP/startup/reconnect/bypass tests |
| WP-06 Assassin | Hybrid profile and cross-boundary controls | Forensic network denial, privacy route validation, controlled exchange and integrity tests |
| WP-07 UX | Boot chooser and active-mode status | Clear distinctions, accessible navigation, warnings and recovery paths |
| WP-08 Release assurance | Security and privacy evidence pack | Independent review, SBOM, known limitations, tested recovery and no unresolved critical blocker |

## Threat model prompts

- **Investigator:** accidental writes to evidence, wrong-device selection, tool-induced modification, evidence contamination, malicious evidence files, compromised acquisition tools, missing provenance.
- **Clandestine:** direct-network fallback, DNS/IPv6/UDP leaks, Tor startup races, application bypass, fingerprinting, account correlation, malicious endpoints, persistent artifacts.
- **Assassin:** evidence contamination through network-facing apps, cross-workspace file/clipboard leakage, network access by forensic tools, import/export tampering, shared-kernel compromise, mistaken mode assumptions.
- **All modes:** malicious firmware/peripherals, compromised kernel or initramfs, supply-chain compromise, user error, physical access, RAM remanence, external storage and network metadata.

## UX and boot menu direction

The initial boot chooser should present the three names with a short purpose statement and a concise warning. Avoid theatrical claims or implying that the mode guarantees stealth or evidence admissibility. The active mode must remain visible after boot and be queryable by the user.

Suggested labels:
1. **INVESTIGATOR** — Forensics and evidence integrity.
2. **CLANDESTINE** — Privacy-focused computing.
3. **ASSASSIN** — Controlled forensic + privacy workflow.

## Implementation order and current state

1. **Now:** finish Phase 02 base image verification. No mode runtime code before the base image is proven to build and boot.
2. **In parallel:** complete shared threat model, mode requirements, package policy, and profile contract.
3. **After foundation gate:** implement common boot/profile selection and storage baseline.
4. Implement and test Investigator, then Clandestine, then Assassin. The order can be adjusted only with documented dependency and risk analysis.
5. Conduct cross-mode regression and independent security review.

## Explicit non-goals and limitations

- No custom kernel or bootloader in the initial implementation.
- No promise of perfect anonymity, undetectability, guaranteed memory erasure, or forensic admissibility.
- No automatic access to internal disks.
- No direct network exception for protected traffic when Tor is unavailable.
- No unrestricted network access for forensic acquisition tools.
- No covert intrusion or unauthorized targeting capability.
- No physical USB writing, firmware change, internal-disk modification, or persistence activation without separate approval.

## Planning exit criteria

Planning is ready for implementation when the three mode threat models, requirements and traceability, package allowlists, profile schema, firewall/storage policy, test plans, recovery procedures, and UX flow are reviewed and internally consistent. Runtime implementation still remains blocked by the Phase 02 foundation gate.
