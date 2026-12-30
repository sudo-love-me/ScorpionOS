# ScorpionOS threat model — initial

**Status:** Initial working document; requires review and expansion.

## Assets

- User files and personal information.
- Disk encryption keys and account credentials.
- System integrity, boot configuration, and update trust.
- Network identity and session credentials.
- Availability and recoverability of the operating system.

## Threat scenarios

- Malicious or compromised desktop applications.
- Malicious packages, repositories, or build dependencies.
- Local unprivileged users attempting privilege escalation.
- Network attackers targeting exposed services.
- Supply-chain compromise of source, CI actions, build hosts, or artifacts.
- Physical access to a powered-off or running laptop.
- Accidental destructive operations by users or software.

## Security objectives

- Least privilege for desktop and system components.
- Authenticated package and update metadata.
- Isolation of untrusted applications.
- Encryption at rest with a usable recovery path.
- Enforcing mandatory access control.
- Reproducible and traceable build artifacts.
- Fail-safe behavior for privileged operations.
- Minimal collection and retention of telemetry.

## Trust assumptions and limitations

The desktop is not trusted to authorize privileged operations by itself.
A privileged service must independently validate every request and enforce
authorization. Secure Boot does not protect a compromised running kernel or
unlocked session. Full-disk encryption does not protect data after a device
is unlocked and compromised. TPM measurements can change after firmware or
boot updates, so recovery must be tested.

## Phase 0 exclusions

No custom authentication service, credential vault, disk management service,
installer, network-facing daemon, or automatic firmware updater is implemented
in this phase.

## Review checklist

- [ ] Identify assets and data flows for each new component.
- [ ] Document privilege boundaries and authorization.
- [ ] Review dependencies, provenance, licenses, and advisories.
- [ ] Document unsafe Rust and FFI boundaries; unsafe is currently forbidden.
- [ ] Test malformed and oversized inputs.
- [ ] Ensure logs exclude secrets and personal data.
- [ ] Define recovery and rollback behavior before destructive changes.
