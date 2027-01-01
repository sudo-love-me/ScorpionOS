# ScorpionOS

**A Debian-based, privacy-focused live operating system for authorized digital forensics and defensive cybersecurity — with three distinct boot modes.**

> **Status: Pre-alpha.** ScorpionOS is still establishing and validating its Debian live-image foundation. The three-mode architecture is approved product direction, but the modes, privacy enforcement, forensic workflows, and user interface are **not implemented**. It is not ready for daily use and must not be treated as a production privacy, anonymity, or forensic platform.

ScorpionOS is designed around a volatile live session, no automatic internal-drive mounting, carefully controlled network access, and curated tools for authorized defensive work. Its identity is expressed through three explicit boot modes: **INVESTIGATOR**, **CLANDESTINE**, and **ASSASSIN**.

## Product identity — three boot modes

| Mode | Purpose | Intended operating posture |
|---|---|---|
| **INVESTIGATOR** | Digital forensics and evidence integrity | Read-only-first evidence handling, acquisition safeguards, hashing, examination, and chain of custody. Network disabled by default during acquisition. |
| **CLANDESTINE** | Privacy-focused computing and research | Tor-protected supported network traffic or blocked, fail-closed firewall policy, minimal services, and volatile session. |
| **ASSASSIN** | Controlled forensic + privacy workflow | Selected forensic tools remain network-denied by default; approved research applications use the protected network path; evidence exchange is explicit and integrity-checked. |

These names identify workflows, not guarantees. ASSASSIN is a defensive hybrid workflow, not a promise of invisibility or a capability for unauthorized intrusion.

The authoritative design is [ADR 0007 — Three-Mode Product Architecture](docs/decisions/0007-three-mode-product-architecture.md). The implementation sequence and acceptance criteria are in the [Three-Mode Product and Engineering Plan](docs/roadmap/SCORPIONOS_THREE_MODE_PLAN.md).

## Shared architecture principles

- **Debian Stable, amd64:** Debian 13 Trixie is the current prototype baseline, subject to lifecycle tracking.
- **Live-first:** boot from removable media; no internal-disk installer in the initial product scope.
- **Volatile by default:** persistence is off by default; internal drives are not automatically mounted.
- **Fail-closed networking:** protected application traffic is routed through Tor or blocked. A desktop toggle is not the security boundary.
- **Evidence integrity:** acquisition safeguards, hashes, provenance, repeatable workflows, and chain-of-custody records.
- **Least privilege and isolation:** forensic tools, network-facing applications, and untrusted evidence must have explicit boundaries.
- **Rust-first system layer:** use Rust for ScorpionOS-owned components where it improves safety or maintainability; retain mature upstream components.
- **Measured claims:** do not claim perfect anonymity, guaranteed amnesia, or forensic admissibility.

The first implementation is planned as one Debian live image with three separately configured boot entries. They initially share the same Linux kernel and privileged foundation. **Separate boot entries are not kernel-level isolation.** A shared-kernel compromise can affect all modes.

## Planned capability areas

The curated toolkit is expected to cover authorized evidence acquisition and examination, filesystem and artifact analysis, hashing, recovery, network diagnostics, packet analysis, host auditing, and isolated malware-analysis research. Each tool must pass provenance, license, privilege, isolation, and maintenance review before inclusion.

Forensic acquisition should prefer validated hardware write blockers where appropriate. A software read-only flag alone is not equivalent to physical write protection.

## Privacy and security limitations

Tor does not automatically anonymize every application or file. It does not remove file metadata, prevent account-based identification or browser fingerprinting, defeat compromised endpoints, or eliminate all traffic correlation. MAC randomization is only a limited local-network privacy measure.

A volatile live session does not prove that no traces remain. Firmware, UEFI variables, RAM remanence, peripherals, external devices, network metadata, and user actions may retain information. ScorpionOS does not inherit Tails' audits or security assurances.

## Development roadmap and current priority

The [Three-Mode Product and Engineering Plan](docs/roadmap/SCORPIONOS_THREE_MODE_PLAN.md) is the current mode-specific planning baseline. The [Master Development Roadmap](docs/roadmap/MASTER_ROADMAP.md) has been reconciled to the proposed Debian 13 live-only platform and three-mode direction. Historical Fedora-era ADR 0001 is marked superseded by ADR 0008; historical references remain for decision traceability and are not current platform guidance.

**Current priority: finish the Debian live-image foundation.** Before mode implementation, the current guarded build must produce an artifact with provenance, a second build must be compared, and the ISO must complete a conclusive QEMU/OVMF UEFI boot test in a disposable VM without host block devices.

## Development safety

Development validation is VM-first. No physical USB write, firmware change, internal-disk modification, or installation is authorized by the three-mode architecture decision. Destructive or security-sensitive operations require separate explicit approval after their risks and alternatives are explained.

## Governance

- [Architecture decisions](docs/decisions/)
- [Master Development Roadmap](docs/roadmap/MASTER_ROADMAP.md)
- [Three-Mode Product and Engineering Plan](docs/roadmap/SCORPIONOS_THREE_MODE_PLAN.md)
- [Requirements](docs/requirements/requirements.csv)
- [Security risk register](docs/security/RISK_REGISTER.csv)
- [Verification test register](docs/verification/TEST_REGISTER.csv)
- [Engineering baseline](docs/governance/ENGINEERING_BASELINE.md)

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md) before contributing or reporting a vulnerability. Original source code and build configuration are intended to use Apache-2.0; documentation is intended to use CC BY 4.0. Third-party components retain their upstream licenses.
