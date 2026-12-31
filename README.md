# ScorpionOS

**A privacy-first, Tails-inspired live Linux operating system with a Rust-first system layer.**

> **Status: Pre-alpha — Debian live-image pipeline prototype in progress; the ScorpionOS runtime and privacy controls are not implemented.** ScorpionOS is not ready for daily use and must not be treated as a production privacy or anonymity system.

ScorpionOS is designed primarily as an amnesic live operating system that boots from removable media, avoids writing to the host computer's internal storage by default, and routes supported network activity through Tor with fail-closed protections. Optional encrypted persistence may be provided as a separate, explicit choice. ScorpionOS is inspired by the security goals and design patterns of Tails; it is not a clone and does not inherit Tails' security assurances.

## Project goals

- Provide a usable live environment that minimizes session traces on the host.
- Enforce Tor-first networking for supported applications and prevent silent direct-network fallback.
- Keep persistence disabled by default; offer feature-scoped encrypted persistence only after threat review.
- Provide a curated, maintained cybersecurity toolkit from authenticated software sources.
- Use mature Linux kernel, drivers, boot, and security infrastructure.
- Build ScorpionOS-owned system utilities and services in Rust where it provides a clear safety or maintenance benefit.
- Protect novice users with clear security state, safe defaults, and understandable warnings.

## Approved architecture direction

| Area | Direction |
| --- | --- |
| Base | Debian Stable; Debian 13 Trixie is the current baseline, subject to lifecycle tracking |
| Primary product | Amnesic live USB environment |
| Image builder | Debian `live-build` is the preferred first prototype candidate; proposed, not yet accepted ([ADR 0006](docs/decisions/0006-debian-live-image-builder-selection.md)) |
| Desktop | KDE Plasma remains a candidate; evaluate against GNOME for resource use, accessibility, security integration, and maintainability |
| Kernel | Debian-supported Linux kernel |
| Networking | Tor-first; enforced routing, DNS/IPv6 leak testing, and fail-closed behavior |
| Persistence | Off by default; optional encrypted, feature-scoped persistence |
| Internal storage | No automatic mounting; default policy must prevent host-disk writes |
| Security | Least privilege, application isolation, authenticated updates, measured claims |
| Packages | Debian APT packages and Flatpak only where justified and safely integrated |
| Boot | Established UEFI boot chain; no custom bootloader initially |
| Development | Rust-first for ScorpionOS-owned components; upstream C/C++ retained |

These are architecture decisions and requirements, not implemented features. The base-distribution and desktop choices remain subject to compatibility, lifecycle, and resource testing.

## Cybersecurity toolkit

The planned toolkit is curated for authorized defensive work: network diagnostics and packet analysis, host auditing and hardening, vulnerability assessment, digital forensics, and isolated malware-analysis research. Inclusion does not imply that every tool is safe in every context. High-risk tools must run in isolated environments, and users must only test systems they own or are explicitly authorized to assess.

## Important limitations

Amnesia is not proof that no trace exists. Firmware, UEFI variables, RAM remanence, peripherals, network metadata, external devices, and user actions can retain information. Tor does not automatically anonymize every application or prevent account-based identification, browser fingerprinting, malicious endpoints, or all traffic correlation. ScorpionOS must publish measured limitations and must not promise perfect anonymity.

## Development roadmap

The **[Master Development Roadmap](docs/roadmap/MASTER_ROADMAP.md)** links to a dedicated plan for every phase. Roadmap phases are plans, not completed features. A phase is complete only after its acceptance criteria are tested and documented.

**Current engineering focus — Phase 02:** prepare a minimal Debian 13 amd64 live-image prototype using the proposed `live-build` workflow. The first prototype excludes the desktop, Tor customization, persistence, cybersecurity toolkit, installer, non-free firmware, and third-party repositories. It must be built and boot-tested only in disposable virtual machines, with no host block devices or physical USB passthrough. The builder selection remains provisional until build provenance, package manifest, artifact hash, second-build comparison, and QEMU/OVMF boot evidence are reviewed. See [Phase 02 — Base Distribution and Image Pipeline](docs/roadmap/phases/02-base-distribution-image-pipeline.md), [ADR 0006](docs/decisions/0006-debian-live-image-builder-selection.md), and the [Debian live-image prototype build and verification procedure](docs/build/DEBIAN_LIVE_BUILD_PROTOTYPE.md).

All device testing must follow the [Device Test Readiness and First-Attempt Success Gate](docs/governance/DEVICE_TEST_READINESS.md): testing is conducted in planned batches, with at least a 90% evidence-based engineering confidence estimate before a batch starts. The threshold is not a guarantee and does not replace owner approval for risky operations.

## Safety notice

Initial development uses source review and disposable virtual machines. No physical USB writing, firmware change, internal disk modification, or installation is authorized by this architecture approval. ScorpionOS must not auto-mount the host's internal storage in its amnesic profile.

## Contributing and licensing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md) before contributing or reporting a vulnerability. Original source code and build configuration are intended to use Apache-2.0; documentation is intended to use CC BY 4.0. Third-party components retain their upstream licenses.
