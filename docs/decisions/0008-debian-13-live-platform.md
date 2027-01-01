# ADR 0008: Debian 13 Trixie live-only platform baseline

- **Status:** Accepted by project-owner direction on 2027-01-01
- **Date:** 2027-01-01
- **Decision owner:** Project owner
- **Supersedes:** ADR 0001 (Fedora platform proposal)
- **Scope:** Initial distribution, live-image delivery model, security baseline, and product boundary

## Context

The initial ScorpionOS platform proposal selected Fedora, KDE Plasma, and RPM
packaging for a conventional installed desktop operating system. Subsequent
project direction is a Debian-based live environment with three selectable
operational modes. The repository's main branch still contains Fedora-era
architecture and roadmap language, so the platform decision must be made
explicit and traceable before implementation expands.

ScorpionOS is an early-stage project. The initial release must prioritize a
small, auditable live-image foundation and must not imply that a general-purpose
installed operating system, Windows replacement, or internal-disk installer
already exists.

## Decision

The proposed initial platform is **Debian 13 (Trixie), amd64, live-only**,
using Debian's supported Linux kernel and Debian package ecosystem.

The initial deliverable is a bootable live image. It is not an installer and
must not automatically partition, format, mount, or write to internal disks.
Any later installation capability requires a separate product decision,
threat model, safety design, and explicit project-owner approval.

The initial platform baseline uses:

- Debian 13 Trixie repositories and package management (APT and .deb).
- Debian's supported kernel and initramfs tooling.
- AppArmor as the default mandatory access-control framework where supported
  by the selected Debian kernel and userspace configuration.
- A minimal, documented live environment with explicit service and package
  allowlists.
- A common live foundation for the three product modes defined by ADR 0007.
- Volatile-by-default sessions and no automatic internal-drive mounting.

This ADR does not select a desktop environment, assert that AppArmor policy is
already implemented, or claim anonymity, forensic soundness, kernel isolation,
or reproducible builds. Those require separate decisions and test evidence.

## Alternatives considered

1. **Fedora installed desktop:** rejected for the initial scope because it
   preserves the earlier installed-desktop direction rather than the selected
   live-only product boundary.
2. **A custom kernel:** rejected for the initial implementation because
   hardware support, maintenance, and security engineering would materially
   expand the first delivery scope.
3. **Debian 13 live image:** selected as the smallest maintainable foundation
   for the current product direction.

## Security and operational constraints

- Build inputs, repositories, package versions, and signing metadata must be
  pinned or recorded sufficiently to reproduce and audit the build.
- APT repository metadata and packages must be authenticated; no unauthenticated
  repository or package installation is permitted.
- AppArmor policy must be explicit and tested before describing confinement as
  enforced.
- Networking must fail closed for any mode that requires protected routing.
- Internal disks must not be automatically mounted or modified.
- Forensic workflows must preserve source media, distinguish originals from
  working copies, and record evidence hashes and custody events.
- Shared-kernel limitations must be disclosed; separate boot profiles do not
  create kernel-level isolation.
- No privacy, anonymity, amnesia, or forensic-soundness claim is accepted
  without defined threat models and repeatable verification evidence.

## Consequences

The project must update architecture, security, licensing, and roadmap
documentation to remove obsolete Fedora, SELinux, RPM, KDE-as-a-decision, and
installed-Windows-replacement assumptions. Installer work is out of scope for
the initial live-only milestone.

The build and UEFI acceptance gates remain mandatory. A successful CI run or
a documentation decision does not prove that an ISO builds, is reproducible,
or boots.

## Verification

Acceptance requires:

1. Repository documentation consistently identifies Debian 13 Trixie and
   live-only initial scope.
2. Build-time repositories and snapshot inputs are controlled and authenticated.
3. A disposable clean build succeeds.
4. A second clean build is compared with diffoscope and differences are
   classified with evidence.
5. The image boots under QEMU/OVMF with no host disks attached.
6. Internal-disk non-mount/non-write behavior is tested.
7. AppArmor status and selected policies are verified on the built image.

The platform direction is accepted. The verification criteria above remain
release and implementation gates; this ADR does not claim that any runtime
security capability is already implemented or verified.
