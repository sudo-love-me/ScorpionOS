# ADR 0001: Use Fedora Linux as the initial platform

- **Status:** Superseded by [ADR 0008](0008-debian-13-live-platform.md)
- **Date:** 2026-12-30
- **Superseded:** 2027-01-01

## Context

ScorpionOS initially considered a conventional installed desktop operating
system for modern x86-64 laptops. Fedora, KDE Plasma, and RPM packaging were
proposed as the platform foundation.

## Historical decision

The original proposal was to use Fedora Linux and its supported kernel, KDE
Plasma on Wayland, and RPM packaging. This decision is retained for historical
traceability only and is no longer the project direction.

## Supersession

ADR 0008 replaces this proposal with a Debian 13 (Trixie), live-only initial
platform. ScorpionOS is not currently a Windows replacement or an installed
desktop distribution. The initial deliverable is a bootable live environment;
an installer and internal-disk installation workflow are out of scope.

## Consequences

Do not use this ADR as authority for new implementation. Follow ADR 0008 and
the currently accepted live-image and product-architecture decisions.
