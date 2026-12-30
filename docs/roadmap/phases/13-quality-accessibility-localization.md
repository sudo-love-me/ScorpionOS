# Phase 13 — Quality Engineering, Accessibility and Localization

**Status:** Continuous; formal release gate  
**Depends on:** All user-facing phases  
**Exit gate:** Defined test coverage, accessibility acceptance, and privacy/security claims backed by evidence.

## Work packages

1. Test pyramid: unit, component, integration, system, hardware-in-loop, boot, network, storage, update, recovery, and acceptance.
2. Regression suite for no-host-write behavior, Tor fail-closed routing, DNS/IPv6 leaks, persistence boundaries, and shutdown cleanup.
3. Hardware matrix across CPU, GPU, Wi-Fi, audio, input, displays, docks, and suspend/resume.
4. Accessibility: keyboard, screen reader, focus order, contrast, motion reduction, zoom, scaling, and plain-language security indicators.
5. Localization: translation workflow, locale formats, input methods, fonts, and right-to-left support assessment.
6. Usability sessions with novice and advanced users; explain Tor, persistence, and limitations accurately.
7. Performance budgets: boot, idle RAM, battery, wake, app launch, image size, and optional AI inference.
8. Reliability: stress, soak, thermal, battery, low memory, network loss, Tor restart, and interrupted operations.
9. Security regression tests and fuzzing for parsers and privileged interfaces.
10. Collect only opt-in test feedback; redact diagnostics and do not upload by default.

## Owner approvals

External analytics, user research recording, automatic crash uploads, system identifier collection, and any network test that contacts third-party systems.

## Acceptance criteria

- Release blockers have objective pass/fail criteria.
- No-host-write and Tor leak tests are automated where feasible.
- Core flows pass keyboard and accessibility testing.
- Performance is measured on target hardware and limits are published.
- Security/privacy claims match the evidence.
