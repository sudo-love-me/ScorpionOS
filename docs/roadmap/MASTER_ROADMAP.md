# ScorpionOS Master Development Roadmap

**Status:** Proposed programme baseline  
**Owner:** Project owner  
**Technical execution:** ScorpionOS engineering  
**Target:** x86_64 UEFI live environment, initially validated on a Lenovo ThinkPad T480s  
**Platform baseline:** Debian 13 (Trixie), amd64, live-only; Debian-supported Linux kernel; APT/dpkg; AppArmor as the default MAC framework, pending runtime policy verification

> This roadmap describes planned work, not completed capability. A phase is complete only when its exit criteria are supported by evidence tied to an exact commit and test environment.

## Product vision and scope

ScorpionOS is a Debian-based bootable live environment with three selectable
operational modes:

- **INVESTIGATOR — Forensics:** authorized evidence acquisition, preservation,
  examination, and reporting.
- **CLANDESTINE — Privacy:** privacy-focused workflows with protected network
  paths that fail closed when protection is unavailable.
- **ASSASSIN — Hybrid:** controlled combination of forensic tools and
  privacy-protected research, with explicit boundaries between them.

All modes share the initial Debian kernel, initramfs, and privileged base.
Separate boot entries or profiles do not provide kernel-level isolation.
A compromised shared kernel or privileged service can affect every mode.

The initial product is live-only. It is not an installed desktop distribution,
Windows replacement, or installer. Internal-disk installation, automatic
partitioning, formatting, migration, and writes are out of scope. Any future
installer proposal requires a separate product decision, threat model, safety
design, recovery plan, and explicit owner approval.

Amnesic-by-default behavior is a shared platform property across all three
modes, not a fourth mode. Persistence remains off by default.

ScorpionOS will not promise universal anonymity, perfect amnesia, forensic
soundness, immunity from malware, or protection against compromised firmware
or hardware. Such claims require defined threat models and repeatable evidence.

## Programme principles

1. **Live-only first.** Deliver and verify the Debian 13 live image before
   expanding into unrelated installation or desktop-distribution scope.
2. **Use Debian's package ecosystem.** Use authenticated APT repositories and
   .deb packages. Do not plan Fedora, RPM, or SELinux as the platform baseline.
3. **AppArmor is a starting framework, not proof of enforcement.** Verify
   loaded profiles, policy coverage, and runtime enforcement on the built image.
4. **Fail closed.** Invalid mode profiles and unavailable protected network
   paths must not fall back to weaker defaults or direct networking.
5. **No automatic internal-disk access.** Do not mount, unlock, partition,
   format, or write to internal disks in the initial product.
6. **Evidence integrity is explicit.** Separate source evidence, working copies,
   and exports; record hashes and custody events; use hardware write blockers
   where appropriate.
7. **Amnesic-by-default is tested.** Volatile storage, swap, hibernation, logs,
   caches, crash dumps, and persistence behavior require negative tests.
8. **Shared-kernel limits are disclosed.** Three profiles are not three
   independent security domains.
9. **Supply-chain provenance matters.** Pin build tools and inputs, verify
   signed metadata, inventory licenses, generate SBOMs, and compare clean builds.
10. **No release based only on a successful boot.** Release requires build,
    reproducibility, UEFI, security, privacy, hardware, and recovery evidence.

## Master phase index

Phases may overlap only when dependencies and risk gates permit it.

| Phase | Scope | Completion outcome |
|---|---|---|
| [00 — Governance, requirements and threat model](phases/00-governance-requirements-threat-model.md) | Product charter, owner approvals, threat model, requirements, success metrics | Approved baseline and decision register |
| [01 — Development foundation and engineering quality](phases/01-development-foundation.md) | Repository, exact toolchain, CI, coding standards, dependency and license controls | Repeatable, reviewable development process |
| [02 — Debian 13 base distribution and live-image pipeline](phases/02-base-distribution-image-pipeline.md) | Debian Trixie, live-build, immutable snapshots, provenance, reproducibility | Bootable, traceable live image |
| [03 — UEFI boot, Debian kernel and hardware enablement](phases/03-boot-kernel-hardware.md) | Boot chain, supported kernel, firmware, hardware inventory | Reliable UEFI boot and supported-hardware matrix |
| [04 — Live storage, filesystems and recovery](phases/04-storage-filesystems-recovery.md) | Read-only base, volatile overlay, no internal-disk access, evidence-media handling | Verified live storage and safe evidence handling |
| [05 — Core system services and device management](phases/05-core-services-device-management.md) | Minimal services, users, sessions, IPC, devices, time, logs | Stable live-system service layer |
| [06 — Networking and connectivity](phases/06-networking-connectivity.md) | Network interfaces, firewall, DNS, Tor integration, leak testing | Reliable connectivity with mode-specific fail-closed policy |
| [07 — Security architecture and hardening](phases/07-security-hardening.md) | AppArmor, sandboxing, Secure Boot, secrets, updates, incident response | Measured security baseline and tested controls |
| [08 — Live desktop environment and ScorpionOS UX](phases/08-desktop-environment-ux.md) | Desktop selection, shell, launcher, settings, accessibility | Coherent, accessible live-session experience |
| [09 — Applications, Debian packaging and compatibility](phases/09-applications-packaging-compatibility.md) | APT/dpkg, .deb, curated mode-specific applications | Curated live application set and provenance policy |
| [10 — Live environment](phases/10-installer-live-environment.md) | Live boot, mode selection, session lifecycle | Safe live experience; installer explicitly out of scope |
| [11 — Local research and defensive cybersecurity AI](phases/11-local-ai.md) | Local inference, curated knowledge, RAG, policy, isolation, evaluation | Offline-capable, bounded AI assistant |
| [12 — Shared volatile live-session baseline](phases/12-amnesiac-usb-mode.md) | Volatile sessions, persistence-off default, no internal-disk writes | Shared amnesic-by-default behavior verified across all modes |
| [13 — Quality engineering, accessibility and localization](phases/13-quality-accessibility-localization.md) | Automated/manual testing, accessibility, language and usability | Release-quality user experience and test coverage |
| [14 — Release engineering, updates and lifecycle](phases/14-release-engineering-lifecycle.md) | Signing, repositories, SBOM, update/rollback, support lifecycle | Secure, maintainable release process |
| [15 — Hardware expansion and ecosystem](phases/15-hardware-expansion-ecosystem.md) | More devices, peripherals, developer APIs, community and documentation | Broader hardware and contributor readiness |
| [16 — Advanced research](phases/16-advanced-research.md) | Experimental kernel/platform research | Evidence-based research without destabilizing live platform |

## Cross-cutting workstreams

- **Security:** threat modeling, secure design review, dependency review,
  vulnerability response, fuzzing, least privilege, and adversarial testing.
- **Privacy:** data minimization, explicit network routing, no silent telemetry,
  retention limits, and non-PII logs.
- **Evidence integrity:** read-only acquisition where possible, device identity
  preflight, cryptographic hashes, chain-of-custody records, and controlled
  import/export boundaries.
- **Reliability:** crash handling, bounded resource use, safe failure, and
  repeatable recovery procedures.
- **Usability:** plain-language mode selection, visible security state,
  accessibility, keyboard navigation, assistive technology, and localization.
- **Supply chain:** immutable inputs, signed metadata, provenance, SBOM,
  license review, isolated builds, and reproducibility.
- **Rust quality:** safe Rust by default, explicit review for unsafe boundaries,
  structured non-PII diagnostics, strict input validation, and tests.

## Approval model

The owner approves product direction and material risk. Engineering may
perform reversible, non-destructive work within an approved scope.

**Explicit approval is required before:**

- Writing to, repartitioning, formatting, or erasing any physical disk.
- Mounting or unlocking internal disks outside the defined read-only discovery
  behavior.
- Changing firmware settings, Secure Boot keys, TPM state, boot order, or
  firmware.
- Enabling persistence or changing the persistence-off default.
- Allowing AI to access network services, personal files, shell commands,
  system tools, or privileged operations.
- Enabling telemetry, remote diagnostics, automatic data collection, or
  third-party cloud inference.
- Changing firewall defaults, reducing AppArmor/sandbox protections, or
  granting broad privileges.
- Publishing a release that changes boot, update, privacy, evidence, or
  recovery behavior.

Every approval request must state the exact change, benefit, scope, risks,
affected devices/data, safer alternatives, rollback/recovery plan, and
reversibility.

## Owner decision register

| Decision | Current direction | Status |
|---|---|---|
| Initial platform | Debian 13 Trixie, amd64, live-only | Proposed in ADR 0008 |
| Kernel | Debian-supported upstream Linux kernel | Proposed baseline |
| MAC framework | AppArmor; profiles and enforcement must be verified | Proposed baseline |
| Package management | APT/dpkg and .deb | Proposed baseline |
| Desktop environment | Evaluate options; no selection made here | Open |
| Product modes | INVESTIGATOR, CLANDESTINE, ASSASSIN | Defined in ADR 0007; implementation pending |
| Session storage | Volatile by default; persistence off | Requirement; implementation pending |
| Internal disks | No automatic mount or write | Requirement; test evidence pending |
| Installer | Excluded from initial live-only product | Out of scope |
| Local AI | Local inference, least-privilege broker, no unrestricted command execution | Proposed |
| Release | Signed artifacts, SBOM, reproducible build evidence | Planned |

## Milestones and release gates

- **M0 — Architecture baseline:** requirements, threat model, ADRs, and phase
  plans reconciled and reviewed.
- **M1 — Buildable prototype:** guarded Debian live build, pinned inputs,
  provenance, clean rebuild comparison, and QEMU/OVMF boot.
- **M2 — Hardware alpha:** live USB boots on target hardware; hardware inventory
  is captured without internal-disk writes.
- **M3 — Mode foundation:** validated profile selection, common volatile
  session, and visible mode state.
- **M4 — Security/privacy alpha:** AppArmor policy verified, Tor enforcement
  tested fail-closed, and evidence boundaries tested.
- **M5 — AI preview:** local-only, isolated, evaluated assistant with explicit
  permission boundaries.
- **M6 — Release candidate:** regression, security, privacy, usability,
  performance, and hardware acceptance complete.
- **M7 — Stable live release:** signed artifacts, SBOM, reproducibility evidence,
  support policy, release notes, and incident process.

## Initial hardware constraints

The first target is the Lenovo ThinkPad T480s. Exact Wi-Fi/Bluetooth chipset,
firmware state, TPM availability, Secure Boot state, and storage layout must
be discovered rather than assumed.

The internal SSD must not be modified during validation. VM and disposable
test-media work comes first. Any later physical-media write requires explicit
device identification, backup and recovery preparation, and separate approval.

## Definition of done for every phase

A phase is done only when its scope and acceptance criteria are met, tests are
recorded with exact commit and evidence, security/privacy implications are
reviewed, documentation and recovery instructions are updated, known
limitations are recorded, and no unresolved critical/high defect remains
without a documented owner-approved exception.

## Research references

- [Debian documentation](https://www.debian.org/doc/)
- [Debian Live Manual](https://live-team.pages.debian.net/live-manual/)
- [Debian snapshot archive](https://snapshot.debian.org/)
- [Linux Security Module documentation](https://www.kernel.org/doc/html/latest/admin-guide/LSM/index.html)
- [AppArmor documentation](https://apparmor.net/)
- [systemd documentation](https://www.freedesktop.org/software/systemd/man/latest/)
- [UEFI specifications](https://uefi.org/specifications)
- [Tails documentation](https://tails.net/doc/) — reference for live/amnesic
  design, not evidence that ScorpionOS inherits Tails' anonymity properties.

Research references are starting points. Versions, support windows,
implementation details, and licenses must be rechecked when each phase is
implemented.
