# Phase 03 — UEFI Boot, Kernel and Hardware Enablement

**Status:** Planned  
**Depends on:** Phase 02  
**Exit gate:** Documented boot trust chain and supported-hardware test matrix.

## Work packages
1. Inventory UEFI firmware, Secure Boot state, TPM 2.0 availability, IOMMU capability, CPU features, RAM, storage, graphics, Wi-Fi, Bluetooth, audio, camera, touchpad, keyboard, sensors, docks and ports.
2. Use established signed boot components; document each verification boundary, key ownership and recovery path.
3. Configure supported upstream Linux kernel and modules; track kernel support and CVEs.
4. Validate Intel graphics acceleration, display modes, suspend/resume, brightness, external displays, audio, microphone, webcam, Wi-Fi, Bluetooth, touchpad, function keys, USB, SD reader and docking.
5. Evaluate fwupd/LVFS availability and device-specific firmware update process.
6. Enforce module signing/lockdown where supported by the chosen Secure Boot chain.
7. Maintain hardware compatibility matrix: tested, works with limitation, unsupported, not tested.
8. Test kernel panic, failed boot, fallback kernel, initramfs regeneration, and recovery boot.

## Owner approvals
Firmware changes, Secure Boot key enrollment/rotation, TPM clearing, firmware flashing, and bootloader changes require explicit approval. Explain bricking/lockout risk and recovery route first.

## Acceptance criteria
- Boot chain and recovery documented.
- No unverified driver downloaded from random sources.
- Hardware inventory is captured without exposing unnecessary unique identifiers.
- Sleep/wake and all critical devices pass repeated tests on target hardware.
