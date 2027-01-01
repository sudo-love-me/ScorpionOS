# Boot flow

**Status:** Proposed — Phase 0

## Intended flow

1. UEFI firmware initializes platform hardware and selects a boot entry.
2. Firmware verifies boot components when Secure Boot is enabled and the
   installed trust chain is correctly provisioned.
3. A maintained boot manager loads the Debian-supported Linux kernel and
   initramfs from the ScorpionOS live image.
4. The initramfs performs only the storage discovery required to locate and
   activate the live image; it must not automatically mount internal disks.
5. The kernel starts the system init process.
6. systemd starts the minimum required live-system services and mode setup.
7. A validated mode profile is applied before user applications start.
8. The selected graphical session starts using the desktop environment chosen
   by a separate, reviewed implementation decision.

Exact boot manager, signing, initramfs, and image layout choices will be
documented after VM and hardware testing.

## Security requirements

- Do not disable Secure Boot as a routine workaround.
- Do not claim Secure Boot guarantees a fully trusted running system.
- Keep secrets and recovery credentials outside the repository and image.
- Do not make TPM-bound unlock the only recovery path.
- Verify image checksums and provenance before writing removable media.
- Fail closed if mode-profile validation or required security policy setup fails.
- No internal-disk auto-mount, partition, format, or write operation is in scope.

## Phase 0 test boundary

Only disposable virtual-machine boot testing is in scope. No installer,
partition editor, or disk-erasure functionality is included.
