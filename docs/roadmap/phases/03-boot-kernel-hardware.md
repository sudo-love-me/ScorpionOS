# Phase 03 — UEFI Boot, Kernel and Hardware Enablement

**Status:** Planned  
**Depends on:** Phase 02  
**Exit gate:** Documented live boot trust chain and supported-hardware test matrix.

## Work packages

1. Inventory UEFI firmware, Secure Boot state, TPM 2.0 availability, CPU features, RAM, storage, graphics, Wi-Fi, Bluetooth, audio, camera, touchpad, keyboard, sensors, docks and ports.
2. Use established signed boot components; document verification boundaries, key ownership, and recovery.
3. Configure a Debian-supported upstream Linux kernel and modules; track support windows and CVEs.
4. Validate Intel graphics, display modes, suspend/resume, brightness, external displays, audio, microphone, webcam, Wi-Fi, Bluetooth, touchpad, function keys, USB, SD reader, and docking.
5. Evaluate firmware update tooling and device-specific update procedures; firmware flashing remains owner-approval gated.
6. Test module signing/lockdown where supported by the selected Secure Boot chain.
7. Maintain hardware compatibility matrix: tested, works with limitation, unsupported, not tested.
8. Test kernel panic, failed boot, fallback kernel, initramfs regeneration, and recovery boot.
9. Verify live media boot without attaching or mounting the host's internal disk in VM tests.

## Owner approvals

Firmware changes, Secure Boot key enrollment/rotation, TPM clearing, firmware flashing, bootloader changes, and physical USB writes require explicit approval.

## Acceptance criteria

- Boot chain and recovery documented.
- No unverified drivers from untrusted sources.
- Hardware inventory avoids unnecessary unique identifiers.
- Critical devices and suspend/resume pass repeated target-hardware tests.
- Internal storage remains unmounted and unchanged during approved live tests.
