# Phase 09 — Applications, Debian Packaging and Compatibility

**Status:** Planned  
**Depends on:** Phases 02, 05, 07, and 08  
**Exit gate:** Safe application lifecycle and documented compatibility tiers for the live image.

## Work packages

1. Use Debian APT/dpkg and authenticated Debian repositories for base/system
   packages; use .deb packages. Do not plan RPM as the system package format.
2. Evaluate Flatpak only for applications where its runtime, sandbox, size,
   provenance, and maintenance costs are justified.
3. Provide software-source, publisher, permission, license, and update
   provenance information for included applications.
4. Verify package signatures, repository metadata, package hashes, and
   repository priority.
5. Curate a minimal live application set for INVESTIGATOR, CLANDESTINE, and
   ASSASSIN; mode-specific application allowlists must be testable.
6. Review file, removable-media, camera, microphone, location, and network
   permissions.
7. Review fonts, codecs, printing, scanning, document formats, and peripheral
   support before inclusion.
8. Define optional developer tools separately from the minimum live base.
9. Document application uninstall, user-data retention, and volatile-session
   behavior.

Windows application replacement or compatibility is not an initial product
objective. Do not promise Wine/Proton compatibility without a separately
approved use case and reproducible compatibility tests.

## Owner approvals

Adding proprietary software, telemetry-enabled applications, commercial
codecs, broad application permissions, or third-party repositories.

## Acceptance criteria

- Software sources are authenticated and packages have provenance.
- Application permissions are understandable and testable.
- Mode-specific application allowlists are verified.
- Compatibility claims are based on reproducible tests.
- User-data retention and live-session cleanup are documented.
