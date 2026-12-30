# ScorpionOS Master Development Roadmap

**Status:** Proposed programme baseline  
**Owner:** Project owner  
**Technical execution:** ScorpionOS engineering  
**Target platform:** x86_64 UEFI PCs, initially validated on Lenovo ThinkPad T480s  
**Foundation:** Fedora-based Linux distribution, KDE Plasma on Wayland, systemd, NetworkManager, SELinux enforcing, LUKS2  
**Planning rule:** A phase is complete only when its exit criteria are evidenced. Dates are not promises; dependencies and test results determine progression.

> This roadmap describes the intended full operating-system lifecycle. It is not a claim that the features already exist. All privileged, destructive, privacy-sensitive, or security-degrading changes require explicit owner approval after a risk explanation.

## Product vision

ScorpionOS aims to combine:
- A refined, coherent desktop experience with macOS-level attention to interaction and visual detail.
- Familiar workflows and practical Windows application compatibility where technically possible.
- Linux transparency, customization, package ecosystem, and security controls.
- Rust-first development for ScorpionOS-owned system utilities and services where Rust is a sound engineering choice.
- An optional, fully local AI assistant restricted by product policy to research and defensive cybersecurity assistance.
- A future USB-based Amnesiac Mode designed to minimize traces on the host computer.

ScorpionOS will not promise universal Windows application compatibility, perfect anonymity, immunity from malware, or protection against a compromised firmware/hardware supply chain.

## Programme principles

1. **Ship a working Linux-based OS before researching a custom kernel.** Do not replace mature kernel, driver, boot, storage, networking, or security components merely to make the project Rust-only.
2. **Default deny for privileged operations.** UI confirmation is not a security boundary; privileged actions require narrow system services, authorization, validation, and audit records that avoid PII.
3. **No destructive installer defaults.** Never infer the target disk. Show exact model, capacity, serial suffix where safe, partition layout, encryption effects, and data-loss warning. Require explicit confirmation.
4. **Encryption is not a backup.** Recovery keys and tested backups are separate requirements.
5. **Secure Boot, measured boot, encryption, SELinux, firewall, sandboxing, and signed updates solve different problems.** Use defense in depth.
6. **AI is untrusted software.** Treat prompts, retrieved documents, model output, tools, plugins, and downloaded models as untrusted. The AI must not receive unrestricted root access or execute commands without a constrained approval flow.
7. **Amnesiac means a tested no-write policy, not a marketing label.** Internal disks remain untouched by default; persistence is off by default and separately approved.
8. **Accessibility, localization, privacy, and recovery are core OS capabilities**, not post-launch polish.
9. **Supply-chain provenance matters.** Pin and review dependencies, verify signatures and checksums, inventory licenses, generate SBOMs, and sign release artifacts.
10. **No release based solely on a successful boot.** Every release needs reproducible build evidence, hardware test results, security review, recovery tests, and documented known issues.
11. **Language boundaries are explicit.** Rust is preferred for new ScorpionOS-owned services and utilities; C/C++ remain for established upstream components and platform integration; QML/JavaScript are UI technologies, not privileged authorities. See the [Language Strategy](../architecture/language-strategy.md) and [ADR 0003](../decisions/0003-language-and-implementation-boundaries.md).

## Master phase index

Each phase title links to its detailed plan. Phases may overlap only when their dependency and risk gates permit it.

| Phase | Scope | Completion outcome |
|---|---|---|
| [00 — Governance, requirements and threat model](phases/00-governance-requirements-threat-model.md) | Product charter, owner approvals, threat model, requirements, success metrics | Approved baseline and decision register |
| [01 — Development foundation and engineering quality](phases/01-development-foundation.md) | Repository, toolchain, CI, coding standards, dependency and license controls | Repeatable, reviewable development process |
| [02 — Base distribution and image pipeline](phases/02-base-distribution-image-pipeline.md) | Fedora base, image composition, package policy, reproducibility | Bootable, traceable ScorpionOS image |
| [03 — UEFI boot, kernel and hardware enablement](phases/03-boot-kernel-hardware.md) | Boot chain, kernel configuration, drivers, firmware, hardware inventory | Reliable UEFI boot and supported hardware matrix |
| [04 — Storage, filesystems and recovery](phases/04-storage-filesystems-recovery.md) | Partitioning, Btrfs evaluation, LUKS2, backups, rollback, recovery | Safe storage and tested recovery workflows |
| [05 — Core system services and device management](phases/05-core-services-device-management.md) | systemd, users, sessions, IPC, devices, time, logs | Stable operating-system service layer |
| [06 — Networking and connectivity](phases/06-networking-connectivity.md) | NetworkManager, Wi-Fi, Bluetooth, firewall, DNS, VPN | Reliable connectivity with secure defaults |
| [07 — Security architecture and hardening](phases/07-security-hardening.md) | SELinux, sandboxing, Secure Boot, TPM, secrets, updates, incident response | Measured security baseline and threat-tested controls |
| [08 — Desktop environment and ScorpionOS UX](phases/08-desktop-environment-ux.md) | KDE customization, shell, launcher, dock, settings, accessibility | Coherent daily-use desktop |
| [09 — Applications, package management and compatibility](phases/09-applications-packaging-compatibility.md) | RPM, Flatpak, software center, app lifecycle, Wine/Proton | Curated app ecosystem and compatibility policy |
| [10 — Installer, live environment and migration](phases/10-installer-live-environment.md) | Live image, installation, partition preview, migration, rollback | Safe install/uninstall/recovery experience |
| [11 — Local research and defensive cybersecurity AI](phases/11-local-ai.md) | Local inference, curated knowledge, RAG, policy, isolation, evaluation | Offline-capable, bounded AI assistant |
| [12 — Amnesiac USB Mode](phases/12-amnesiac-usb-mode.md) | Read-only live boot, RAM session, network privacy, optional encrypted persistence | Independently tested amnesiac operating mode |
| [13 — Quality engineering, accessibility and localization](phases/13-quality-accessibility-localization.md) | Automated/manual testing, accessibility, language and usability | Release-quality user experience and test coverage |
| [14 — Release engineering, updates and lifecycle](phases/14-release-engineering-lifecycle.md) | Signing, repositories, SBOM, update/rollback, support lifecycle | Secure, maintainable release channel |
| [15 — Hardware expansion and ecosystem](phases/15-hardware-expansion-ecosystem.md) | More devices, peripherals, developer APIs, community and documentation | Broader hardware and contributor readiness |
| [16 — Advanced research: custom kernel and platform evolution](phases/16-advanced-research.md) | Experimental Rust kernel, alternative architectures, long-term R&D | Evidence-based decisions; no destabilization of stable OS |

## Cross-cutting workstreams

These apply to every phase:

- **Security engineering:** threat modeling, secure design review, dependency review, vulnerability response, fuzzing where appropriate, least privilege, and red-team testing.
- **Privacy engineering:** data minimization, transparent telemetry policy (off by default unless approved), retention limits, local-first processing, and no secret/PII leakage in logs.
- **Reliability:** crash handling, watchdogs where appropriate, atomic updates, rollback, backup and restore testing, and graceful failure.
- **Usability:** clear language, consistent interaction patterns, keyboard navigation, assistive technology, high contrast, scaling, and localization.
- **Supply chain:** pinned inputs, signed artifacts, provenance, SBOM, license review, build isolation, and reproducibility checks.
- **Documentation:** user guides, administrator guides, recovery procedures, security advisories, known issues, and release notes.
- **Rust quality:** safe Rust by default, explicit review for any unsafe boundary, structured non-PII diagnostics, input validation, and tests. Rust is not a substitute for architecture or review.
- **Language interoperability:** document FFI/IPC contracts, validate data at each trust boundary, and apply language-appropriate format, lint, test, and static-analysis tooling.

## Approval model

The owner approves product direction and material risk. Engineering may proceed with reversible, non-destructive work inside an approved scope.

**Approval required before:**
- Writing to, repartitioning, formatting, or erasing any physical disk.
- Changing firmware settings, Secure Boot keys, TPM state, boot order, or firmware.
- Enabling automatic TPM-bound unlock or changing recovery-key handling.
- Enabling persistent storage in Amnesiac Mode.
- Allowing AI to access network services, personal files, shell commands, system tools, or privileged operations.
- Enabling telemetry, remote diagnostics, automatic data collection, or third-party cloud inference.
- Changing firewall defaults, disabling SELinux, reducing sandboxing, or granting broad privileges.
- Publishing a release that changes encryption, boot, update, or recovery behavior.

Every approval request must state: **what changes; why; exact scope; expected benefit; risks and failure modes; what data/devices are affected; safer alternatives; rollback/recovery plan; and whether the change is reversible.**

## Owner decision register

Decisions are proposed, not silently finalized:

| Decision | Current engineering recommendation | Owner status |
|---|---|---|
| Production base | Fedora-based distribution; retain upstream Linux kernel | Proposed |
| Desktop | KDE Plasma on Wayland, customized with a coherent ScorpionOS design system | Proposed |
| Language strategy | Rust-first; C for kernel/drivers; C++ for KDE/Qt; QML/JavaScript for UI; Bash/Python for controlled tooling | **Approved 2026-12-30** |
| Security MAC | SELinux enforcing | Proposed |
| Disk encryption | LUKS2; recovery key and restore process mandatory | Proposed |
| Filesystem | Evaluate Btrfs snapshots/rollback against operational complexity before locking | Open |
| Package formats | RPM for base/system; Flatpak for desktop apps where suitable | Proposed |
| Boot chain | Established UEFI boot chain; signed components and Secure Boot support | Proposed |
| Local AI | Local inference, no cloud requirement, least-privilege broker, no unrestricted command execution | Proposed |
| AI model licensing | Verify each model's license, provenance, redistribution, and acceptable-use terms before bundling | Open |
| Amnesiac persistence | Off by default; encrypted opt-in only after threat-model review | Proposed |
| Initial install | Replace Windows only after explicit disk confirmation, backup restore test, and recovery-media validation | Owner previously selected replacement; execution still gated |

## Milestones and release gates

- **M0 — Architecture baseline:** requirements, threat model, decision log, and phase plans approved.
- **M1 — Buildable prototype:** CI green, image pipeline documented, VM boots, no physical disk touched.
- **M2 — Hardware alpha:** live USB boots on target ThinkPad, hardware inventory complete, core devices function.
- **M3 — Desktop alpha:** login/session, shell, networking, storage, apps, and accessibility baseline usable.
- **M4 — Secure install beta:** encryption, Secure Boot path, installer safety, updates, recovery and restore tests pass.
- **M5 — AI preview:** local-only, isolated, evaluated assistant with explicit permission boundaries.
- **M6 — Amnesiac preview:** no-write live mode verified on test hardware, internal disk protections tested, privacy limitations documented.
- **M7 — Release candidate:** regression, security, usability, performance, update/rollback, and hardware acceptance complete.
- **M8 — Stable release:** signed artifacts, SBOM, reproducible build evidence, support policy, release notes, incident process.

## Initial hardware constraints

The first target is the Lenovo ThinkPad T480s with Intel Core i7-8650U, 16 GB RAM, Intel UHD Graphics 620, and a 256 GB-class internal SSD. Exact Wi-Fi/Bluetooth chipset, firmware state, TPM availability, Secure Boot state, and storage layout must be discovered rather than assumed.

The internal SSD must not be modified during Phase 0 validation. VM and USB tests come first. Before any eventual replacement of Windows: verify backups by restoring sample data, create Windows recovery media, save and verify the BitLocker/device-encryption recovery key, confirm firmware access, and show the exact target disk for explicit approval.

## Definition of done for every phase

A phase is done only when:
- Its scope and acceptance criteria are met.
- Tests and their results are recorded.
- Security and privacy implications are reviewed.
- Documentation and recovery instructions are updated.
- Known limitations and deferred risks are recorded.
- No unresolved critical/high severity defect remains without a documented owner-approved exception.
- Any owner approvals are recorded with scope and rationale.

## Research references

- [Linux kernel threat model](https://www.kernel.org/doc/html/latest/admin-guide/LSM/index.html) and [kernel threat-model documentation](https://www.kernel.org/doc/html/latest/process/threat-model.html)
- [Linux Security Module documentation](https://www.kernel.org/doc/html/latest/admin-guide/LSM/index.html)
- [systemd documentation](https://www.freedesktop.org/software/systemd/man/latest/)
- [Fedora documentation](https://docs.fedoraproject.org/)
- [UEFI specifications](https://uefi.org/specifications)
- [NIST AI Risk Management Framework](https://www.nist.gov/itl/ai-risk-management-framework) and [Generative AI Profile](https://doi.org/10.6028/NIST.AI.600-1)
- [Tails documentation](https://tails.net/doc/) — reference for live/amnesic design; not a promise that ScorpionOS will inherit Tails' anonymity properties.
- [Flatpak documentation](https://docs.flatpak.org/) and [RPM documentation](https://rpm.org/documentation.html)

Research references are starting points. Specific versions, support windows, implementation details, and licenses must be rechecked when each phase is implemented.
