# ScorpionOS

**A secure, customizable Linux-based desktop operating system with a Rust-first system layer.**

> **Status: Pre-alpha — Phase 0.** ScorpionOS is under active architecture and foundation development. It is not ready for daily use or installation on a primary computer.

ScorpionOS aims to combine a polished, approachable desktop experience with Linux hardware compatibility, privacy, security, and customization. The initial platform direction is a Fedora-based Linux distribution using KDE Plasma on Wayland. Its approved implementation strategy is **Rust-first, Linux-compatible, and C/C++-interoperable**: Rust is preferred for suitable new ScorpionOS-owned system components, while mature upstream C/C++ and Qt/KDE components are retained. See [ADR 0003](docs/decisions/0003-language-strategy.md) for the complete language roles and security rules.

## Project goals

- Deliver a polished and accessible desktop experience.
- Use the Linux kernel and established drivers for broad hardware support.
- Build new system utilities and services in Rust where practical.
- Apply secure defaults, least privilege, application isolation, and authenticated updates.
- Provide transparent development, reproducible builds, and an open contribution process.

## Initial architecture direction

| Area | Direction |
| --- | --- |
| Base | Fedora Linux |
| Desktop | KDE Plasma / Wayland |
| Kernel | Fedora-supported Linux kernel |
| Language strategy | Rust-first; upstream C/C++, Qt/QML, and minimal architecture-specific Assembly retained where appropriate |
| Image build | Evaluate mkosi and Fedora image-building tools |
| Storage | Btrfs evaluation |
| Encryption | LUKS2 for installed systems |
| Mandatory access control | SELinux enforcing |
| Applications | RPM and Flatpak |
| Boot | Established UEFI boot chain; no custom bootloader initially |

These are proposed decisions, not a claim that all features are implemented.

## Engineering direction and documentation

- [ADR 0003 — Approved language strategy](docs/decisions/0003-language-strategy.md)
- [Documentation alignment plan for the language strategy](docs/governance/DOCUMENTATION_ALIGNMENT_LANGUAGE_STRATEGY.md)

## Development roadmap

The complete programme is maintained in the **[Master Development Roadmap](docs/roadmap/MASTER_ROADMAP.md)**. It links to a dedicated plan for every phase, with work packages, owner approvals, dependencies, and acceptance criteria.

The roadmap covers the full operating-system lifecycle: governance, engineering foundation, distribution and image builds, UEFI boot and hardware, storage and recovery, core services, networking, security, desktop UX, applications, installation, local research and defensive cybersecurity AI, Amnesiac USB Mode, quality and accessibility, release engineering, hardware expansion, and long-term platform research.

Roadmap phases are plans, not completed features. A phase is complete only after its acceptance criteria are tested and documented. Destructive or security-sensitive changes require explicit owner approval.

## Safety notice

ScorpionOS is experimental. Do not install it on a machine containing important data. Do not run disk-partitioning or installation scripts without reviewing their source and verifying backups. Initial development uses virtual machines and removable test media; it must not modify a developer's existing operating-system drive.

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md) before submitting changes or reporting a vulnerability. These policy documents define the current contribution and vulnerability-reporting process.

## Licensing

Original source code and build configuration are intended to be licensed under Apache-2.0. Documentation is intended to use CC BY 4.0. Third-party components retain their upstream licenses; their license and attribution requirements must be respected. See the repository's license files and notices for the current scope.

## Acknowledgements

ScorpionOS builds on the work of the Linux, Fedora, KDE, Rust, and wider open-source communities.
