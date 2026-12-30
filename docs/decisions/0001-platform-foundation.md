# ADR 0001: Use Fedora Linux as the initial platform

- **Status:** Proposed
- **Date:** 2026-12-30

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
