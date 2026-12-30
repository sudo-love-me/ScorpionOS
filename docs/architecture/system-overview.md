# System architecture overview

**Status:** Proposed — Phase 0  
**Initial hardware target:** Lenovo ThinkPad T480s, x86-64 UEFI

## Architecture

ScorpionOS is initially a Fedora-based Linux distribution. The Linux kernel,
existing hardware drivers, systemd, NetworkManager, SELinux, and established
desktop infrastructure provide the platform foundation. KDE Plasma on Wayland
is the initial desktop environment.

The implementation strategy is **Rust-first, Linux-compatible, and C/C++
interoperable**. Rust is preferred for new ScorpionOS-owned services,
utilities, validation libraries, and security-sensitive components where
technically appropriate. C remains part of the kernel, driver, and low-level
upstream ecosystem; C++ remains part of KDE/Qt and other mature components.
QML provides declarative desktop UI, with JavaScript limited to UI behavior.
Bash and Python are used for controlled tooling and non-privileged automation.
Minimal x86-64 assembly is allowed only where architecture-specific operations
require it.

The project does not require Rust-only implementation and will not rewrite
mature upstream components solely to increase Rust usage. See the
[Language Strategy](language-strategy.md) and
[ADR 0003](../decisions/0003-language-and-implementation-boundaries.md).

## Trust domains

1. Applications are untrusted by default. Use Flatpak and explicit permissions
   where possible. Applications do not receive privileged service access.
2. The user session runs desktop and utility processes without root.
3. Privileged services are small, narrowly scoped, and require authorization.
4. The operating system includes the kernel, init, MAC policy, storage, and
   networking subsystems.
5. The boot and firmware domain includes UEFI and verified boot components.

The GUI is not a security boundary. Every privileged service must validate
inputs independently and fail closed.

## Initial platform direction

- Fedora Linux and its supported kernel.
- KDE Plasma on Wayland.
- systemd and NetworkManager.
- SELinux enforcing.
- LUKS2 encryption for installed systems.
- Evaluate Btrfs and supported rollback mechanisms before committing.
- RPM and Flatpak application delivery.
- A maintained UEFI boot chain; no custom bootloader in the first release.

## Phase 0 non-goals

- Replacing the Linux kernel.
- Writing a production bootloader or filesystem.
- Modifying the host operating system's partitions.
- Building a custom installer.
- Implementing TPM-only disk unlock.
- Running privileged AI-generated or downloaded code.

## Hardware validation

The first physical target is a ThinkPad T480s. Exact wireless, audio,
touchpad, firmware, and optional device variants must be discovered from the
machine. VM success is not evidence of physical hardware compatibility.
