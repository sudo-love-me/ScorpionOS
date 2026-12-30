# Phase 03 — UEFI Boot, Kernel and Hardware Enablement

**Status:** Planned  
**Depends on:** Phase 02  
**Exit gate:** Documented live boot trust chain and supported-hardware test matrix. All device testing follows the [90% batch readiness policy](../../governance/DEVICE_TEST_READINESS.md).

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
10. Group related device checks into predeclared batches. Do not start a device-test batch until the documented first-attempt success estimate is at least 90%, all safety-critical prerequisites pass, and the recovery/stop plan is reviewed.
11. Begin with non-destructive VM and read-only inventory batches. VM results alone do not establish physical-device compatibility.
12. Record exact hardware/firmware/build identity, test sequence, expected output, exit status, evidence, deviations, and post-batch review.

## Batch go/no-go gate

- The batch has a unique ID, fixed scope, homogeneous device profile, and reviewed procedure.
- The 90% estimate is evidence-based and conservative; it is an engineering confidence estimate, not a statistical guarantee.
- Unknown safety-critical prerequisites result in NO-GO regardless of the percentage.
- Unexpected output, timeout, identity/hash mismatch, partial write, or security-policy violation stops the batch immediately.
- Destructive operations are never retried automatically.
- Owner approval remains mandatory for USB writes, firmware changes, internal storage access, or other destructive operations.

## Owner approvals

Firmware changes, Secure Boot key enrollment/rotation, TPM clearing, firmware flashing, bootloader changes, internal-disk access, and physical USB writes require explicit approval.

## Acceptance criteria

- Boot chain and recovery documented.
- No unverified drivers from untrusted sources.
- Hardware inventory avoids unnecessary unique identifiers.
- Critical devices and suspend/resume pass repeated target-hardware tests in approved batches.
- Every device batch met the 90% readiness threshold before execution and has a complete evidence record.
- Internal storage remains unmounted and unchanged during approved live tests.
