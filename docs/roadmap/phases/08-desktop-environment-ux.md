# Phase 08 — Desktop Environment and ScorpionOS UX

**Status:** Planned  
**Depends on:** Phases 02 and 05; security baseline from Phase 07  
**Exit gate:** Consistent, accessible, performant desktop that exposes security state without weakening enforcement.

## Work packages

1. Compare KDE Plasma and GNOME for idle RAM, CPU, accessibility, Wayland maturity, integration with live-session security controls, maintenance burden, and customization.
2. Select desktop only after measured VM and target-hardware tests; KDE remains a candidate, not a locked decision.
3. Establish visual design system: typography, spacing, iconography, motion, color tokens, light/dark themes.
4. Design login/lock screen, session startup, panels, launcher, settings/control center, file manager, window management, and notifications.
5. Show clear Tor status, connection state, bridge status, and whether protected networking is active or blocked.
6. Show persistence state and features selected; persistence remains off by default.
7. Provide clear indicators when an app is unsupported by Tor policy or requires a deliberate exception.
8. Design safe dialogs and permission prompts that identify action, privilege, target, and consequence.
9. Test keyboard navigation, screen readers, contrast, reduced motion, scaling, touchpad gestures, multi-monitor, and novice workflows.
10. Establish memory/performance budgets for the T480s and lower-resource hardware.

## Owner approvals

Cloud accounts, sync, telemetry, default apps that transmit data, persistence controls, and any direct-network exception.

## Acceptance criteria

- Desktop selection is evidence-based.
- Tor and persistence state are unambiguous.
- No UI can weaken system-level security enforcement.
- Accessibility and performance criteria pass on target hardware.
