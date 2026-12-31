# ScorpionOS Master Development Roadmap

**Status:** Owner-approved architecture direction; implementation not yet started  
**Owner:** Project owner  
**Technical execution:** ScorpionOS engineering  
**Target platform:** x86_64 UEFI PCs, initially validated on Lenovo ThinkPad T480s  
**Foundation:** Debian Stable live system; Tor-first networking; amnesic-by-default session; optional encrypted persistence

> This roadmap describes the intended full operating-system lifecycle. It is not a claim that features already exist. All privileged, destructive, privacy-sensitive, or security-degrading changes require explicit owner approval after a risk explanation.

## Product vision

ScorpionOS is a privacy-focused, Debian-based live operating system for authorized digital forensics and defensive cybersecurity. Its approved product identity has three separately selectable boot modes: **INVESTIGATOR** (forensics and evidence integrity), **CLANDESTINE** (privacy-focused computing with Tor-protected supported traffic or blocking), and **ASSASSIN** (a controlled hybrid workflow with forensic tools network-denied by default and approved privacy applications on the protected route). The modes initially share one Debian base, kernel, initramfs, and privileged foundation; separate boot entries do not provide kernel-level isolation. See [ADR 0007](../decisions/0007-three-mode-product-architecture.md) and the [Three-Mode Product and Engineering Plan](SCORPIONOS_THREE_MODE_PLAN.md). The common system remains live-first, volatile by default, and avoids automatic internal-drive mounting. Encrypted persistence may be offered only as an explicit, feature-scoped opt-in.

The project will provide a curated set of cybersecurity tools for authorized defensive work, including network diagnostics and packet analysis, host auditing, vulnerability assessment, digital forensics, and isolated malware-analysis research. Tool availability does not grant permission to test systems without authorization.

ScorpionOS is inspired by Tails, not a clone. It does not inherit Tails' audits or security assurances and must not promise perfect anonymity, guaranteed forensic invisibility, or immunity from compromised firmware, malicious peripherals, compromised endpoints, or user mistakes.

## Programme principles

1. **Live-first, no host-disk writes by default.** Internal drives are not automatically mounted. No installer or disk modification is part of the initial product path.
2. **Tor-first, fail closed.** Protected traffic is routed through Tor or blocked; no silent direct-network fallback. The desktop UI is not the enforcement boundary.
3. **Amnesia is an engineering property to test.** RAM-backed session state, no internal swap/hibernation/logs/crash dumps, and shutdown cleanup require evidence. No claim of absolute erasure.
4. **Persistence is off by default.** Optional persistence must be encrypted, feature-scoped, visibly activated, recoverable, and threat-reviewed.
5. **Use a supported Debian base.** Retain mature upstream kernel, drivers, boot, networking, cryptography, and security components.
6. **Rust-first for ScorpionOS-owned components.** Do not rewrite mature upstream code solely to increase Rust usage.
7. **Cybersecurity tools are curated and isolated.** Authenticated sources, license/provenance review, least privilege, and disposable isolation for high-risk analysis.
8. **No AI authority.** AI is untrusted, has no unrestricted root or shell, and cannot weaken network, storage, or security policy.
9. **Privacy is not a UI toggle.** Enforce network and storage policy in privileged services and kernel-level controls where appropriate.
10. **No release based solely on a successful boot.** Require build provenance, hardware results, security review, amnesia and Tor leak tests, recovery tests, and known-issue disclosures.
11. **Batch-only device testing with a 90% first-attempt readiness gate.** Every device-test batch requires a documented, evidence-based engineering confidence estimate of at least 90%, reviewed prerequisites, recovery, and stop conditions. This is a readiness threshold, not a statistically proven guarantee. See [Device Test Readiness](../governance/DEVICE_TEST_READINESS.md).

## Master phase index

| Phase | Scope | Completion outcome |
|---|---|---|
| [00 — Governance, requirements and threat model](phases/00-governance-requirements-threat-model.md) | Product charter, owner approvals, privacy/security threat model, requirements | Approved baseline and decision register |
| [01 — Development foundation and engineering quality](phases/01-development-foundation.md) | Repository, toolchain, CI, coding standards, dependency and license controls | Repeatable, reviewable development process |
| [02 — Debian base and live image pipeline](phases/02-base-distribution-image-pipeline.md) | Debian release, image composition, package policy, reproducibility | Bootable, traceable live image |
| [03 — UEFI boot, kernel and hardware enablement](phases/03-boot-kernel-hardware.md) | Boot chain, kernel, drivers, firmware, target-hardware inventory | Reliable live UEFI boot and supported hardware matrix |
| [04 — Volatile storage, persistence and recovery](phases/04-storage-filesystems-recovery.md) | RAM session, internal-drive protection, encrypted persistence, recovery | Tested no-host-write profile and optional persistence design |
| [05 — Core system services and device management](phases/05-core-services-device-management.md) | systemd, users, sessions, IPC, devices, logs and shutdown | Stable, minimal service layer |
| [06 — Tor networking and connectivity](phases/06-networking-connectivity.md) | Tor enforcement, firewall, DNS, IPv6, bridges, captive portal | Protected traffic is Tor-routed or blocked |
| [07 — Security architecture and hardening](phases/07-security-hardening.md) | Isolation, Secure Boot, storage/network policy, updates, response | Threat-tested privacy and security baseline |
| [08 — Desktop environment and ScorpionOS UX](phases/08-desktop-environment-ux.md) | Desktop selection, shell, settings, privacy/security state | Coherent, accessible, resource-appropriate desktop |
| [09 — Applications, packages and cybersecurity toolkit](phases/09-applications-packaging-compatibility.md) | Debian packages, Flatpak evaluation, app permissions, defensive tools | Curated and authenticated app/tool ecosystem |
| [10 — Live environment, USB lifecycle and recovery](phases/10-installer-live-environment.md) | Live boot, image verification, safe media creation guidance, recovery | Safe live media lifecycle; no default internal install |
| [11 — Local research and defensive cybersecurity AI](phases/11-local-ai.md) | Local inference, curated knowledge, isolation, evaluation | Offline-capable, bounded assistant |
| [12 — Amnesic mode and encrypted persistence](phases/12-amnesiac-usb-mode.md) | Read-only live image, RAM session, Tor enforcement, optional persistence | Independently tested amnesic operating mode |
| [13 — Quality, accessibility and localization](phases/13-quality-accessibility-localization.md) | Automated/manual tests, accessibility, language and usability | Release-quality user experience and evidence |
| [14 — Release engineering, updates and lifecycle](phases/14-release-engineering-lifecycle.md) | Signing, repositories, SBOM, update/rollback, support | Secure, maintainable release channel |
| [15 — Hardware expansion and ecosystem](phases/15-hardware-expansion-ecosystem.md) | More devices, peripherals, APIs, community and documentation | Broader hardware and contributor readiness |
| [16 — Advanced research and platform evolution](phases/16-advanced-research.md) | Kernel and platform R&D | Evidence-based decisions without destabilizing live OS |

## Cross-cutting workstreams

- **Security:** threat modeling, secure design review, dependency review, vulnerability response, fuzzing, least privilege, and independent testing.
- **Privacy:** data minimization, no telemetry by default, retention limits, local-first processing, Tor routing enforcement, and no secret/PII leakage in logs.
- **Amnesia:** internal-drive protection, volatile session state, no internal swap/hibernation, shutdown cleanup, and forensic validation.
- **Reliability:** crash handling, safe shutdown, update integrity, rollback, recovery, and graceful failure.
- **Usability:** plain-language security state, keyboard navigation, accessibility, localization, and clear Tor/persistence indicators.
- **Supply chain:** pinned inputs, signed artifacts, provenance, SBOM, license review, isolated builds, and reproducibility.
- **Rust quality:** safe Rust by default, narrow reviewed unsafe/FFI boundaries, structured non-PII diagnostics, input validation, and tests.
- **Device test governance:** predeclared batches, 90% first-attempt readiness threshold, independent review, strict stop conditions, and evidence capture.

## Approval model

Owner approval is required before:
- Writing a physical USB or disk, repartitioning, formatting, erasing, or installing.
- Changing firmware, Secure Boot keys, TPM state, or boot order.
- Enabling persistence or mounting internal storage.
- Allowing any direct-network exception or weakening Tor enforcement.
- Adding proprietary/non-free components, third-party repositories, or high-risk tools.
- Enabling telemetry, cloud inference, remote diagnostics, or data collection.
- Giving AI write-capable tools, shell, network scanning, or privileged access.
- Weakening sandboxing, service permissions, or update verification.

Each approval request must state exact scope, benefit, risks, affected data/devices, alternatives, rollback/recovery, and reversibility. Meeting the 90% device-test readiness gate does not replace owner approval.

## Owner decision register

| Decision | Direction | Status |
|---|---|---|
| Primary product | Debian-based, privacy-focused live OS for authorized forensics and defensive cybersecurity | **Approved 2026-12-30; three-mode refinement approved 2026-12-31** |
| Boot modes | INVESTIGATOR (forensics); CLANDESTINE (privacy); ASSASSIN (controlled hybrid) | **Approved 2026-12-31; ADR 0007** |
| Mode isolation | Three profiles share the initial kernel and privileged base; no claim of kernel isolation | Initial architecture constraint; stronger isolation requires separate threat review and tests |
| Base distribution | Debian Stable (Debian 13 Trixie current baseline) | Approved direction; lifecycle tracking required |
| Image builder | Debian `live-build` first prototype candidate | [ADR 0006](../decisions/0006-debian-live-image-builder-selection.md) Proposed; accept only after prototype evidence and owner review |
| Network | Tor-first with fail-closed enforcement | Approved direction; design and tests pending |
| Session | Amnesic by default; no internal-drive auto-mount/write | Approved direction; implementation pending |
| Persistence | Optional encrypted, feature-scoped, off by default | Approved direction; detailed design and activation gated |
| Desktop | KDE Plasma vs GNOME | Open; benchmark and compare |
| System languages | Rust-first; C/C++/Assembly retained for upstream/hardware needs | Previously approved |
| Cybersecurity toolkit | Curated, authenticated, defensive and isolated | Approved scope; package list pending |
| Installer | Not part of initial product; live USB first | Approved direction |
| Device testing | Batch-only; at least 90% estimated first-attempt success before execution | Approved 2026-12-30 |
| Custom kernel/bootloader | No initial replacement of mature upstream components | Proposed guardrail |

## Milestones and release gates

- **M0 — Architecture baseline:** requirements, threat model, decision log, and phase plans approved.
- **M1 — Buildable prototype:** CI green, image pipeline documented, disposable VM boots, no host block device attached.
- **M2 — Hardware alpha:** live USB tested only after separate owner approval; inventory complete; internal drive protected; device batch meets 90% readiness gate.
- **M3 — Privacy alpha:** Tor enforcement and fail-closed leak tests pass; amnesic behavior measured.
- **M4 — Desktop alpha:** accessible desktop, session lifecycle, hardware, and core applications usable.
- **M5 — Security beta:** Secure Boot path, signed updates, isolation, persistence threat review and recovery tests pass.
- **M6 — AI preview:** local-only, isolated, evaluated assistant with explicit permission boundaries.
- **M7 — Release candidate:** regression, security, privacy, usability, performance, update, recovery, and hardware acceptance complete.
- **M8 — Stable release:** signed artifacts, SBOM, reproducible build evidence, support policy, release notes, incident process.

## Initial hardware constraints

The first target is the Lenovo ThinkPad T480s with Intel Core i7-8650U, 16 GB RAM, Intel UHD Graphics 620, and a 256 GB-class internal SSD. Exact Wi-Fi/Bluetooth chipset, firmware state, TPM availability, Secure Boot state, and storage layout must be discovered rather than assumed.

The internal SSD must not be modified during development validation. VM tests come first. Physical device testing is conducted only in predeclared batches that pass the 90% first-attempt readiness gate. A physical USB test also requires separate owner approval because writing the image overwrites the selected USB device.

## Definition of done

A phase is done only when its acceptance criteria have test evidence, security/privacy review, updated recovery instructions, documented limitations, and no unresolved critical/high issue without explicit owner risk acceptance.

## Research references

- [Tails documentation](https://tails.net/doc/) — reference for live/amnesic design; not evidence that ScorpionOS inherits Tails' properties.
- [Tor Project documentation](https://support.torproject.org/) — Tor behavior, limitations, and safe use.
- [Debian documentation](https://www.debian.org/doc/) — base distribution and lifecycle.
- [Linux kernel threat model](https://www.kernel.org/doc/html/latest/process/threat-model.html)
- [UEFI specifications](https://uefi.org/specifications)
- [systemd documentation](https://www.freedesktop.org/software/systemd/man/latest/)
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework)

Versions, support windows, implementation details, and licenses must be rechecked when each phase is implemented.
