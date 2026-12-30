# ScorpionOS threat model — privacy-first live system

**Status:** Initial working document; requires formal review and expansion  
**Product direction:** Tails-inspired, amnesic-by-default live OS with Tor-first networking

## Assets

- User files and personal information.
- Session content, credentials, authentication tokens, and browsing activity.
- Network identity and metadata visible to local networks, ISPs, relays, and destinations.
- System integrity, boot configuration, image/update trust, and persistence keys.
- Optional encrypted persistence data.
- Availability and recoverability of the live environment.

## Adversaries and threat scenarios

- Malicious or compromised desktop applications and browser content.
- Malicious packages, repositories, build dependencies, or update infrastructure.
- Local unprivileged processes attempting privilege escalation or policy bypass.
- Network observers, hostile access points, DNS manipulation, traffic correlation, and Tor blocking.
- Malicious or compromised endpoints, account providers, and browser fingerprinting.
- Physical access to a powered-off or running laptop.
- Malicious peripherals, firmware compromise, UEFI variable modification, and hardware supply-chain compromise.
- Accidental internal-disk writes or incorrect removable-media selection.
- RAM remanence, cold-boot attacks, crash dumps, and abrupt power loss.
- Misuse of bundled cybersecurity tools against unauthorized targets.

## Security and privacy objectives

- Internal drives are not automatically mounted and remain unchanged in the amnesic profile.
- Session state is volatile by default; no host-disk swap, hibernation, logs, caches, or crash dumps.
- Protected application traffic is routed through Tor or blocked; no silent direct-network fallback.
- DNS, IPv6, UDP, captive portal, and startup/reconnect behavior are explicitly tested.
- Persistence is disabled by default and, if enabled, is encrypted and feature-scoped.
- Applications and cybersecurity tools run with least privilege and appropriate isolation.
- Package and update metadata are authenticated; build artifacts are traceable.
- Logs exclude secrets and personal data; telemetry is off by default.
- Public claims are limited to behaviors demonstrated by repeatable tests.

## Trust boundaries

The desktop is not trusted to authorize privileged operations. Network enforcement and storage protection must be implemented below the UI and independently validate requests. Retrieved documents and AI outputs are untrusted. Tor does not protect traffic that bypasses Tor and does not prevent identity disclosure through accounts, endpoints, browser fingerprinting, or all traffic correlation.

## Known limitations

Amnesia cannot guarantee zero traces. Firmware, UEFI variables, RAM remanence, malicious peripherals, network metadata, external devices, and user actions may retain information. Tor cannot make every application anonymous and cannot protect against all endpoint compromise or user identification. Secure Boot does not prove that the running system is uncompromised. Encryption does not protect data after it is unlocked.

## Phase 0 exclusions

No physical USB write, installer, partition operation, internal-disk mount, persistence activation, custom authentication service, credential vault, network-facing daemon, or automatic firmware updater is authorized.

## Review checklist

- [ ] Identify assets and data flows for each new component.
- [ ] Document privilege boundaries and authorization.
- [ ] Document Tor routing and every network exception.
- [ ] Test internal-disk no-write behavior and volatile session boundaries.
- [ ] Review dependencies, provenance, licenses, and advisories.
- [ ] Document unsafe Rust and FFI boundaries; unsafe is currently forbidden.
- [ ] Test malformed and oversized inputs.
- [ ] Ensure logs exclude secrets and personal data.
- [ ] Define recovery and rollback before destructive changes.
- [ ] Verify public privacy claims against independent evidence.
