# Phase 09 — Applications, Package Management and Compatibility

**Status:** Planned  
**Depends on:** Phases 02, 05, 07 and 08  
**Exit gate:** Safe application lifecycle and documented compatibility tiers.

## Work packages
1. RPM as base/system package format and Flatpak for suitable desktop applications.
2. Software center with clear publisher, permissions, source, license, update and sandbox information.
3. Package signature verification, repository priority, dependency resolution and rollback behavior.
4. App permissions through portals; removable media, camera, microphone, location and network access.
5. Default apps: browser, mail/calendar choices, office/PDF, media, archive, terminal, backup and settings.
6. Windows compatibility evaluation using Wine/Proton/Bottles; publish per-app compatibility status.
7. Fonts, codecs, printing, scanning, document formats and peripheral support.
8. Developer tools and optional development profile.
9. App uninstall, user data retention, reset and migration policy.

## Owner approvals
Adding proprietary software, telemetry-enabled apps, commercial codecs, broad app permissions or third-party repositories.

## Acceptance criteria
- Software sources are authenticated and packages have provenance.
- App permission model is understandable and testable.
- Compatibility claims are based on reproducible tests.
- Uninstall and data-retention behavior is documented.
