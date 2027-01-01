# Phase 08 — Live Desktop Environment and ScorpionOS UX

**Status:** Planned  
**Depends on:** Phases 02 and 05; security baseline from Phase 07  
**Exit gate:** Consistent, accessible, performant live-session interface.

## Work packages

1. Establish visual design system: typography, spacing, iconography, motion,
   color tokens, light/dark themes.
2. Evaluate desktop/session options against live-image size, accessibility,
   maintainability, privacy, hardware support, and resource budgets. No
   desktop environment is selected by this roadmap update.
3. Design login/session startup, panels, application switcher, notifications,
   launcher/search, settings, file manager, and window management as needed
   for the selected environment.
4. Make active mode and security state visible without exposing sensitive
   activity in logs or notifications.
5. Provide explicit, understandable controls for Wi-Fi, Bluetooth, audio,
   display, power, and supported privacy networking.
6. Use native permission prompts and file selection flows that clearly show
   the action, privilege, target, and consequence.
7. Test keyboard shortcuts, touchpad gestures, multi-monitor behavior, and
   high-DPI scaling on supported hardware.
8. Accessibility: keyboard-only use, screen readers, contrast, reduced motion,
   text scaling, and focus visibility.
9. Performance and memory budgets for the live environment.
10. Visual regression and interaction testing.

## Owner approvals

Cloud accounts, sync, telemetry, default apps that transmit data, and any UI
that hides security-critical consequences.

## Acceptance criteria

- Common live-session tasks are discoverable and consistent.
- Security prompts clearly identify action, privilege, target, and consequence.
- Accessibility and resource budgets are met.
- Usability testing covers novice users and keyboard/accessibility paths.
