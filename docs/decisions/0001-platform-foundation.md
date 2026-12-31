# ADR 0001: Use Fedora Linux as the initial platform

- **Status:** Superseded by ADR 0005 (owner-approved 2026-12-30)
- **Original proposal date:** 2026-12-30

> **Historical record:** This Fedora-based installed-desktop proposal is retained for decision history only. It is not the current ScorpionOS architecture or implementation baseline. ADR 0005 supersedes this proposal and establishes the Debian Stable, privacy-first live-system direction. Debian 13 Trixie is the current implementation baseline; the specific `live-build` selection remains proposed under ADR 0006.

## Context

ScorpionOS targets a modern x86-64 laptop and prioritizes a usable desktop,
hardware compatibility, security maintenance, and sustainable scope. A new
kernel would require substantial driver, power-management, filesystem,
networking, and security engineering before it could serve as a laptop OS.

## Decision

Use Fedora Linux and its supported kernel as the initial platform. Use KDE
Plasma on Wayland for the desktop. Develop ScorpionOS-owned utilities and
services in Rust when appropriate. Keep independent-kernel work isolated as
an experimental research track.

## Consequences

Benefits include mature hardware drivers, upstream security infrastructure,
and an earlier focus on desktop experience. Trade-offs include inheriting
Fedora's release and maintenance schedules and preserving upstream licensing.

## Revisit when

Reconsider only with documented hardware results, a maintenance plan, and a
measurable reason to change the base.
