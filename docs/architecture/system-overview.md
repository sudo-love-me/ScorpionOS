# System architecture overview

**Status:** Proposed — Phase 0  
**Initial hardware target:** Lenovo ThinkPad T480s, x86-64 UEFI

## Architecture

ScorpionOS is initially a Fedora-based Linux distribution. The Linux kernel,
existing hardware drivers, systemd, NetworkManager, SELinux, and established
desktop infrastructure provide the platform foundation. KDE Plasma on Wayland
is the initial desktop environment.

New ScorpionOS services and utilities should use Rust where it provides a
measurable safety or maintenance benefit. Rewriting mature components solely
to increase Rust usage is not a project objective.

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
