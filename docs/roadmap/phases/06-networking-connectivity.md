# Phase 06 — Networking and Tor Enforcement

**Status:** Planned — security-critical  
**Depends on:** Phases 03 and 05  
**Exit gate:** Supported application traffic is Tor-routed or blocked, with measured leak tests.

## Work packages

1. Establish Tor-first routing as the default network policy for supported applications.
2. Design privileged network enforcement and isolation so unprivileged users cannot change routes or bypass Tor.
3. Define application allowlists/profiles and safe treatment of applications that cannot use Tor.
4. Define DNS handling, IPv4/IPv6 policy, UDP behavior, time synchronization, local network access, and captive portal workflow.
5. Ensure Tor failure blocks protected traffic; no silent direct-network fallback.
6. Evaluate bridges and pluggable transports for restrictive networks, with safe configuration and clear status.
7. Configure firewall defaults, loopback/local services, inbound deny-by-default, and IPv6 coverage.
8. Test DNS, WebRTC, IPv6, UDP, application bypass, startup race, reconnect, sleep/resume, and Tor process failure.
9. Separate network diagnostics from anonymity claims; document what metadata remains visible.
10. Keep VPN/proxy support out of the default path unless threat-reviewed; do not stack services without a clear design.

## Owner approvals

Any direct-network exception, local-network exposure, third-party DNS/VPN provider, persistent network identity, remote administration, or firewall weakening.

## Acceptance criteria

- All supported protected traffic is routed through Tor or blocked.
- No DNS/IPv6 or startup race leak in the defined test suite.
- Tor failure produces fail-closed behavior.
- Exceptions are documented, narrow, visible, and testable.
- Privacy claims accurately describe remaining metadata and limitations.
