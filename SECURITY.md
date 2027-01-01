# Security policy

## Reporting a vulnerability

Please do not disclose suspected vulnerabilities in public issues or pull
requests. Use GitHub's private vulnerability reporting feature for this
repository if it is enabled. If unavailable, contact the repository
maintainer privately through the GitHub profile and request a secure reporting
channel. Do not include secrets, personal data, or live credentials in reports.

## Scope

Reports may include privilege-boundary failures, unsafe handling of untrusted
input, update or build integrity issues, application isolation failures,
network fail-open behavior, unintended internal-disk access, evidence
contamination, and vulnerabilities in ScorpionOS-maintained code.

Upstream Debian, Linux kernel, systemd, AppArmor, and third-party issues should
also be reported through their respective security processes.

## Current security posture

ScorpionOS is pre-alpha. Debian 13 is the proposed initial live-only platform.
AppArmor is Debian's default mandatory access-control framework, but the
presence of AppArmor in Debian does not prove that ScorpionOS profiles are
loaded, correctly configured, or enforcing. Runtime state and policy must be
tested on the built image before making an enforcement claim.

The three operating modes share a kernel and privileged base. They are not
independent kernel security domains. Tor protection, volatile-session behavior,
no-automatic-internal-disk access, and evidence-integrity controls must each
be verified with tests before being described as implemented.

No claim of anonymity, amnesia, forensic soundness, or tamper resistance is
made by this policy.

## Response

The project is pre-alpha and has no guaranteed response-time SLA. Reports
will be assessed for impact, reproducibility, affected versions, and
mitigations. Coordinated disclosure is preferred.

## Safe harbor

Good-faith security research that avoids privacy violations, data destruction,
service disruption, and exploitation beyond what is necessary to demonstrate
the issue is welcomed. This policy does not grant permission to access systems
or data you do not own or have authorization to test.
