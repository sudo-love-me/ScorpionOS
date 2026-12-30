# Boot flow

**Status:** Proposed — Tails-inspired live profile

## Intended live boot flow

1. UEFI firmware initializes platform hardware and selects the removable-media boot entry.
2. Firmware verifies boot components when Secure Boot is enabled and the trust chain is correctly provisioned.
3. A maintained boot manager loads the Linux kernel and initramfs from the live image.
4. The initramfs establishes the live root filesystem and required integrity checks.
5. The kernel starts systemd and essential system services.
6. The storage policy blocks automatic mounting or writing to internal host drives.
7. Volatile session storage is established; persistent storage remains unavailable unless the user explicitly enables it.
8. Network enforcement is initialized before ordinary user applications can access the network.
9. Tor connectivity is established or the network remains blocked for traffic that requires Tor.
10. The graphical session starts only after the security state is communicated clearly to the user.

Exact boot manager, signing, initramfs, overlay, and network-enforcement choices require an ADR after VM testing.

## Security requirements

- Do not disable Secure Boot as a routine workaround.
- Do not claim Secure Boot guarantees a fully trusted running system.
- Do not auto-mount internal drives.
- Do not allow user applications to bypass Tor enforcement.
- Do not silently fall back to direct networking when Tor fails.
- Keep persistence off by default.
- Verify image signatures/checksums and provenance before any future media write.
- Document recovery and safe shutdown behavior.

## Phase 0 boundary

Only architecture, documentation, and disposable VM planning are in scope. No physical USB write, installer, partition editor, or internal-disk operation is authorized.
