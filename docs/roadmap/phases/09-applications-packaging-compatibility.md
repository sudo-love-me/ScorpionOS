# Phase 09 — Applications, Packages and Cybersecurity Toolkit

**Status:** Planned  
**Depends on:** Phases 02, 05, 07 and 08  
**Exit gate:** Curated, authenticated application ecosystem with tested permissions and network behavior.

## Work packages

1. Use Debian APT packages from authenticated, supported repositories for base/system software.
2. Evaluate Flatpak for selected desktop applications only where sandboxing and Tor integration can be made reliable; do not assume every Flatpak app is automatically Tor-safe.
3. Software center displays publisher, source, permissions, license, update status, and network policy.
4. Package signature verification, repository priority, dependency resolution, and rollback behavior.
5. App permissions through portals; removable media, camera, microphone, location, and network access.
6. Curate defensive cybersecurity categories: network diagnostics/packet analysis; host auditing/hardening; vulnerability assessment; digital forensics; isolated malware analysis; and authorized penetration-testing utilities.
7. Review each tool's provenance, license, maintenance, privilege requirements, network behavior, and dual-use risk before inclusion.
8. High-risk analysis tools run in disposable VMs or strong isolation; do not run unknown samples on the host session.
9. Document Windows application compatibility as out of scope for the primary live privacy product unless a later measured use case justifies it.
10. Define application uninstall, user data retention, reset, and persistence interaction.

## Owner approvals

Proprietary software, third-party repositories, broad app permissions, direct-network exceptions, and inclusion of tools with high-risk capabilities.

## Acceptance criteria

- Software sources are authenticated and packages have provenance.
- Each bundled tool has a reviewed license and maintenance source.
- Application network policy is tested; unsupported apps cannot silently bypass Tor.
- High-risk tool isolation is verified.
- User understands that tools must only be used on authorized systems.
