# ADR 0005 — Tails-Inspired Privacy-First Live Operating System

- **Status:** Accepted by project owner on 2026-12-30
- **Decision owner:** Project owner
- **Decision scope:** Product direction and architecture baseline
- **Supersedes:** Earlier Fedora-based installed-desktop product direction in the master roadmap and architecture overview

## Context

The project owner has one primary laptop available for development and wants ScorpionOS to prioritize privacy, live USB operation, amnesia, Tor-first networking, optional persistence, and a curated cybersecurity toolkit. A conventional installed desktop distribution would make the internal-disk installation and recovery path a central early dependency. A live-first product better aligns with the stated privacy goals and allows VM-first development without modifying the host drive.

## Decision

ScorpionOS will be developed as a Tails-inspired, privacy-first live Linux operating system.

1. **Base distribution:** Debian Stable is the approved direction. The exact release, lifecycle, image builder, and package set require implementation-time validation.
2. **Live-first product:** The primary product boots from removable media. An internal-disk installer is not part of the initial product scope.
3. **Amnesia:** The default session is volatile and must avoid mounting or writing to host internal storage. Internal swap, hibernation, persistent logs, crash dumps, caches, and indexes must not retain session data on the host.
4. **Tor-first networking:** Supported protected application traffic is routed through Tor or blocked. The design must prevent silent direct-network fallback and test DNS, IPv4, IPv6, UDP, startup, reconnect, and application bypass cases.
5. **Persistence:** Optional encrypted, feature-scoped persistence is permitted as a future capability, disabled by default and activated only by explicit user choice.
6. **Cybersecurity toolkit:** Include a curated set of maintained tools for authorized defensive use, sourced from authenticated repositories. High-risk analysis tools require isolation and clear authorization boundaries.
7. **Desktop:** KDE Plasma and GNOME remain candidates. Selection requires measured resource, accessibility, security-integration, and maintenance evaluation.
8. **System languages:** Retain the previously approved Rust-first strategy for ScorpionOS-owned components while using mature upstream C/C++ and assembly where appropriate.
9. **Boot and kernel:** Retain the supported upstream Linux kernel and established UEFI boot chain. Do not build a custom kernel or bootloader for the initial product.
10. **Development safety:** Begin with documentation, source review, and disposable QEMU/OVMF VMs. No physical USB write, firmware change, or internal-disk operation is authorized by this ADR.

## Security properties and limitations

This decision sets design goals, not verified security properties. Amnesia cannot guarantee that all traces are erased: firmware, UEFI variables, RAM remanence, peripherals, network metadata, external devices, and user actions may retain information. Tor does not automatically anonymize every application and does not prevent all endpoint compromise, account-based identification, browser fingerprinting, or traffic correlation. ScorpionOS must not claim equivalence to Tails or inherit Tails' audits or assurance.

The network enforcement mechanism must be privileged and independent of the desktop UI. Applications must not be able to weaken routing policy. A Tor failure must block protected traffic rather than silently use the direct network.

## Consequences

### Positive

- Aligns product scope with the owner's privacy goals and single-laptop constraint.
- Allows VM-first development without requiring an internal-disk installation.
- Makes storage and network privacy properties explicit, testable requirements.
- Separates optional persistence from the default amnesic experience.
- Creates a defined scope for defensive cybersecurity tooling.

### Costs and trade-offs

- Tor routing and fail-closed enforcement add complexity and may reduce connectivity or compatibility.
- Live-session memory constraints may limit desktop choice and bundled tool count.
- Some applications cannot safely or reliably use Tor and may be blocked.
- Optional persistence weakens the simplicity of a purely amnesic model and needs careful UX and recovery design.
- Debian base selection changes package, image-builder, and maintenance work; earlier Fedora-specific plans must be revised.
- Security claims require independent validation and cannot be inferred from design intent.

## Validation required before release

- Debian base lifecycle and image-builder evaluation.
- QEMU/OVMF boot and image integrity verification.
- Internal-drive no-mount/no-write tests, including swap, logs, caches, crash dumps, and shutdown behavior.
- Tor fail-closed and DNS/IPv4/IPv6/UDP leak tests.
- Desktop performance/accessibility comparison on target hardware.
- Persistence encryption, feature-scope, activation, and recovery tests.
- Cybersecurity-tool provenance, license, isolation, and maintenance review.
- Independent review of public privacy and anonymity claims.

## Approval record

The project owner explicitly approved this architecture pivot on 2026-12-30. Approval does not authorize physical USB writes, firmware changes, internal-disk modifications, persistence activation, or release publication.
