# System architecture overview

**Status:** Platform direction accepted — implementation and mode verification not yet complete
**Initial hardware target:** Lenovo ThinkPad T480s, x86-64 UEFI
**Initial platform:** Debian 13 (Trixie), amd64, live-only

## Architecture

ScorpionOS is a Debian 13 live operating-system project. The initial deliverable
is a bootable live image, not an installed desktop distribution or a Windows
replacement. It uses Debian's supported Linux kernel, initramfs, systemd,
package infrastructure, and hardware support.

The product has three operational modes defined in ADR 0007:
INVESTIGATOR, CLANDESTINE, and ASSASSIN. They share the initial kernel,
initramfs, and privileged base. Mode-specific boot entries and profiles are
policy/configuration separation, not independent kernel security domains.

New ScorpionOS-owned services and utilities may use Rust where it provides a
measurable safety or maintenance benefit. Rewriting mature components solely
to increase Rust usage is not a project objective.

## Trust domains

1. Applications are untrusted by default and receive only explicitly approved permissions.
2. The user session runs desktop and utility processes without root.
3. Privileged services are small, narrowly scoped, and require authorization.
4. The operating-system domain includes the kernel, init, MAC policy, storage, networking, and mode enforcement.
5. The boot and firmware domain includes UEFI and verified boot components.

The GUI is not a security boundary. Every privileged service must validate
inputs independently and fail closed.

## Initial platform baseline

- Debian 13 (Trixie), amd64, with authenticated Debian repositories.
- Debian-supported Linux kernel and initramfs.
- APT and dpkg with .deb packages; no RPM-based platform.
- AppArmor as Debian's default MAC framework, subject to explicit profile
  configuration and runtime verification before claiming enforcement.
- systemd for service management and NetworkManager only where required by the selected live environment.
- A minimal live environment with explicit package and service allowlists.
- Volatile-by-default session storage and no automatic internal-disk mounting.
- Three validated operational mode profiles, with fail-closed selection and
  no assumption that profiles isolate a shared kernel.

The desktop environment is not selected by this document. Any desktop choice
must be justified against image size, accessibility, maintainability, privacy,
and resource requirements.

## Live-only scope and non-goals

- No installer, internal-disk installation, automatic partitioning, formatting, or internal-disk writes in the initial scope.
- No Windows replacement or migration workflow.
- No custom kernel or production bootloader.
- No claim of anonymity, amnesia, forensic soundness, or tamper resistance without a threat model and repeatable evidence.
- No privileged AI-generated or downloaded code execution.

## Hardware validation

The first physical target is a ThinkPad T480s. Exact wireless, audio, touchpad,
firmware, and optional device variants must be discovered from the machine.
VM success is not evidence of physical hardware compatibility. Physical
hardware testing is separate from disposable-VM build and boot gates.
