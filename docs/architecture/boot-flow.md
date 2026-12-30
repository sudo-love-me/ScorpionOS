# Boot flow

**Status:** Proposed — Phase 0

## Intended flow

1. UEFI firmware initializes platform hardware and selects a boot entry.
2. Firmware verifies boot components when Secure Boot is enabled and the
   installed trust chain is correctly provisioned.
3. A maintained boot manager loads the Linux kernel and initramfs.
4. The initramfs performs required storage discovery and unlock operations.
5. The kernel starts the system init process.
6. systemd starts required system services and the graphical login manager.
7. The user session starts KDE Plasma on Wayland.

Exact boot manager, signing, initramfs, and image layout choices will be
documented in an Architecture Decision Record after VM and hardware testing.

## Security requirements

- Do not disable Secure Boot as a routine installation workaround.
- Do not claim Secure Boot guarantees a fully trusted running system.
- Keep disk recovery credentials outside the repository and image.
- Do not make TPM-bound unlock the only recovery path.
- Verify image checksums and provenance before writing removable media.
- Keep boot and recovery procedures documented and testable.

## Phase 0 test boundary

Only virtual machine boot testing is in scope. No installer, partition editor,
or disk-erasure functionality is included.
