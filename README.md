# ScorpionOS

**A secure, customizable Linux-based desktop operating system with a Rust-first system layer.**

> **Status: Pre-alpha — Phase 0.** ScorpionOS is under active architecture and foundation development. It is not ready for daily use or installation on a primary computer.

ScorpionOS aims to combine a polished, approachable desktop experience with Linux hardware compatibility, privacy, security, and customization. The initial platform direction is a Fedora-based Linux distribution using KDE Plasma on Wayland. Rust will be preferred for new system components where it offers a clear safety or maintainability benefit.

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
| System language | Rust for new components where appropriate |
| Image build | Evaluate mkosi and Fedora image-building tools |
| Storage | Btrfs evaluation |
| Encryption | LUKS2 for installed systems |
| Mandatory access control | SELinux enforcing |
| Applications | RPM and Flatpak |
| Boot | Established UEFI boot chain; no custom bootloader initially |

These are proposed decisions, not a claim that all features are implemented.

## Development phases

1. **Phase 0 — Foundation:** architecture, threat model, repository, Rust workspace, build pipeline, and VM boot validation.
2. **Phase 1 — Alpha image:** minimal bootable image, branded desktop baseline, and live USB testing.
3. **Phase 2 — Desktop experience:** Scorpion shell integrations, launcher, dock, settings, and system utilities.
4. **Phase 3 — Security:** encryption, access control, signed updates, recovery, and rollback testing.
5. **Phase 4 — Compatibility:** hardware validation, installer, application packaging, and Windows application compatibility evaluation.
6. **Experimental kernel:** separate research track; not part of the production system until it meets explicit reliability and compatibility gates.

## Safety notice

ScorpionOS is experimental. Do not install it on a machine containing important data. Do not run disk-partitioning or installation scripts without reviewing their source and verifying backups. Initial development uses virtual machines and removable test media; it must not modify a developer's existing operating-system drive.

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md) before submitting changes or reporting a vulnerability. These policy documents will be added in the foundation milestone.

## Licensing

Original source code and build configuration are intended to be licensed under Apache-2.0. Documentation is intended to use CC BY 4.0. Third-party components retain their upstream licenses; their license and attribution requirements must be respected. The repository's license files and notices will define the exact scope.

## Acknowledgements

ScorpionOS builds on the work of the Linux, Fedora, KDE, Rust, and wider open-source communities.
