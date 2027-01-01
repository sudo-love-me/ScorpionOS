# Phase 03 — UEFI Boot, Debian Kernel and Hardware Enablement

**Status:** Planned  
**Depends on:** Phase 02  
**Exit gate:** Documented boot trust chain and supported-hardware test matrix.

## Work packages

1. Inventory UEFI firmware, Secure Boot state, TPM 2.0 availability, IOMMU
   capability, CPU features, RAM, storage, graphics, Wi-Fi, Bluetooth, audio,
   camera, touchpad, keyboard, sensors, docks, and ports.
2. Use Debian-supported signed boot components where available; document each
   verification boundary, key ownership, and recovery path.
3. Use the Debian-supported Linux kernel and modules; track kernel support,
   security updates, and CVEs.
4. Validate Intel graphics acceleration, display modes, suspend/resume,
   brightness, external displays, audio, microphone, webcam, Wi-Fi, Bluetooth,
   touchpad, function keys, USB, SD reader, and docking.
5. Evaluate Debian-supported firmware packages and fwupd/LVFS availability;
   review firmware licensing and provenance before inclusion.
6. Evaluate module signing and kernel lockdown where supported by the selected
   boot chain and hardware.
7. Maintain a hardware compatibility matrix: tested, works with limitation,
   unsupported, or not tested.
8. Test kernel panic, failed boot, fallback kernel, initramfs regeneration,
   and recovery boot.
9. Verify that boot and hardware discovery do not automatically mount or write
   to internal storage.

## Owner approvals

Firmware changes, Secure Boot key enrollment/rotation, TPM clearing, firmware
flashing, and bootloader changes require explicit approval. Explain bricking
or lockout risk and recovery route first.

## Acceptance criteria

- Boot chain and recovery are documented.
- No unverified driver or firmware is downloaded from untrusted sources.
- Hardware inventory avoids unnecessary unique identifiers.
- Sleep/wake and critical devices pass repeated tests on target hardware.
- Internal disks remain untouched during the live hardware inventory workflow.
