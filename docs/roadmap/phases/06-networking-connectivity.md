# Phase 06 — Networking and Connectivity

**Status:** Planned  
**Depends on:** Phases 03 and 05  
**Exit gate:** Stable connectivity with explicit firewall and privacy behavior.

## Work packages
1. NetworkManager profiles for Ethernet, Wi-Fi, hotspots and VPN.
2. Wi-Fi chipset/driver compatibility, WPA2/WPA3, certificate validation and safe roaming.
3. Bluetooth pairing, device trust, visibility and service exposure.
4. Host firewall defaults, loopback/local service policy, inbound deny-by-default and IPv6 coverage.
5. DNS resolver, DNS-over-TLS/HTTPS options, captive portal behavior and leak tests.
6. VPN integration and kill-switch design; avoid claiming anonymity from VPN use.
7. Proxy, time sync, network diagnostics and offline mode.
8. MAC randomization policy and compatibility trade-offs.
9. Network namespace/sandbox profiles for risky applications and AI tools.

## Owner approvals
Opening inbound ports, enabling remote access, changing firewall defaults, sending diagnostic traffic, third-party DNS/VPN providers and MAC randomization exceptions.

## Acceptance criteria
- Firewall rules tested for IPv4 and IPv6.
- No unnecessary listening services.
- Wi-Fi credentials are not exposed in logs or unprotected files.
- VPN failure and DNS leak behavior are tested and documented.
