# System architecture overview

**Status:** Proposed — Tails-inspired privacy-first pivot approved 2026-12-30  
**Initial hardware target:** Lenovo ThinkPad T480s, x86-64 UEFI

## Product definition

ScorpionOS is primarily an amnesic live Linux operating system. It is designed to boot from removable media, keep session data in volatile memory where practical, avoid writing to the host's internal storage by default, and route supported network traffic through Tor. Persistence is a separate opt-in capability and must never be silently enabled.

This architecture is inspired by Tails' privacy and amnesia goals. It does not claim equivalence with Tails, inherit its audits, or guarantee anonymity or forensic invisibility.

## Platform foundation

- Debian Stable is the approved base direction, subject to release lifecycle, package availability, hardware support, and image-build evaluation.
- Use the Debian-supported Linux kernel and upstream drivers.
- Keep the desktop choice open between KDE Plasma and GNOME until measured resource, accessibility, security integration, and maintenance comparisons are complete. The earlier KDE preference is a candidate, not a final selection.
- Use established UEFI boot components; do not create a custom bootloader in the initial product.
- Use systemd and mature networking/security infrastructure where supported.
- Rust is preferred for new ScorpionOS-owned services and utilities where it provides measurable safety or maintainability benefits. Do not rewrite mature upstream components solely to increase Rust usage.

## Trust domains

1. **Applications:** untrusted by default; no privileged service access. Network access is mediated by the Tor enforcement design.
2. **User session:** runs without root; UI state is not a security boundary.
3. **Privileged broker/services:** small, narrowly scoped, authenticate callers, validate all inputs, and fail closed.
4. **Network enforcement:** owns routing policy and prevents supported application traffic from bypassing Tor. Unprivileged applications must not be able to weaken enforcement.
5. **Live system:** kernel, initramfs, immutable/verified image, boot chain, and system services.
6. **Persistence boundary:** isolated encrypted storage, disabled by default, with feature-specific user selection and explicit warnings.
7. **Firmware/hardware:** UEFI and device firmware remain outside the operating system's full control and are explicit threat-model limitations.

## Amnesia and storage policy

- Internal drives are not mounted automatically.
- The amnesic profile must not write session data, swap, logs, crash dumps, caches, or indexes to internal storage.
- Use RAM-backed temporary storage where feasible; memory pressure and crash behavior must be tested.
- A verified/read-only live system image is preferred.
- Shutdown memory-clearing measures reduce some remanence risks but cannot guarantee erasure from all hardware.
- Persistence is off by default and must be encrypted, feature-scoped, clearly displayed, and separately threat-reviewed.
- Never claim secure deletion of SSD or flash storage without evidence.

## Tor-first networking

- Tor routing is enforced below the desktop UI, using a privileged network policy and isolation boundaries.
- Supported application traffic must not silently fall back to direct networking if Tor is unavailable.
- DNS, IPv4, IPv6, UDP, captive portal, time synchronization, bridges, and local-network exceptions require explicit policies and tests.
- Any exception must be narrow, visible, justified, and approved.
- Tor protects only traffic actually routed through it; non-Tor applications and user identity/account behavior remain risks.

## Cybersecurity tools

The system may include a curated set of defensive tools from authenticated repositories. Tool categories include network diagnostics/packet analysis, host auditing, vulnerability assessment, digital forensics, and isolated malware analysis. High-risk tools must use sandboxing or disposable virtual machines. Authorization and scope must be explicit; no bundled tool should imply permission to test third-party systems.

## Phase 0 non-goals

- Replacing the Linux kernel or writing a custom bootloader.
- Modifying the host operating system's partitions.
- Writing a physical USB image or installing ScorpionOS.
- Enabling persistence.
- Claiming complete anonymity, guaranteed amnesia, or immunity from forensic recovery.
- Granting AI or desktop applications unrestricted privileged access.

## Hardware validation

The first target is a ThinkPad T480s. Exact wireless, audio, touchpad, firmware, storage, and optional device variants must be discovered. VM success is not evidence of physical hardware compatibility.
