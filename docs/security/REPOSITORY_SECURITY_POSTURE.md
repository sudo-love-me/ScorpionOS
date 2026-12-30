# Repository Security Posture Baseline

- Document ID: SEC-GOV-001
- Status: Proposed operational checklist
- Owner: Project owner
- Approver: Project owner
- Created: 2026-12-30
- Applies to: GitHub repository and its CI/CD configuration

## 1. Purpose and boundary

This checklist defines the repository-level controls ScorpionOS should configure and verify before accepting security-sensitive code or producing release artifacts.

It is a control plan, not evidence that GitHub settings are enabled. Repository settings may require owner/admin access and must be verified in GitHub's Settings interface. This document does not change those settings, merge pull requests, or grant permission to publish or install an OS image.

## 2. Required repository controls

The owner should configure and record evidence for each applicable control.

| Control | Required configuration | Verification evidence |
| --- | --- | --- |
| Default branch protection | Protect `main`; prevent force pushes and deletion; require pull requests; require at least one approval where a second qualified reviewer exists; dismiss stale approvals after new commits; require conversation resolution. | Screenshot or exported settings record; test that direct pushes are rejected. |
| Required CI | Require the applicable Rust, documentation, dependency, and security checks before merge. Require branches to be up to date where practical. | Branch ruleset screenshot and a test PR showing required checks block merge when failing. |
| Admin bypass | Disable bypass for routine changes where supported. Any emergency bypass must be documented with owner, reason, commit, and follow-up review. | Ruleset configuration and exception record. |
| Secret scanning | Enable secret scanning where available; enable push protection where available. | Settings evidence and safe test procedure using provider-approved test tokens only; never test with real credentials. |
| Dependabot alerts | Enable vulnerability alerts and review alerts promptly. | Security overview evidence and dated review record. |
| Dependabot security updates | Enable automated security update PRs where supported; review version and compatibility changes before merging. | Settings evidence and sample PR review record. |
| Private vulnerability reporting | Enable GitHub private vulnerability reporting if available. Confirm the SECURITY.md fallback remains current. | Repository security settings evidence and a documented non-production test of the reporting path. |
| Actions permissions | Set workflow token default to read-only. Restrict actions to trusted sources where feasible. Keep third-party actions pinned to full commit SHAs and review updates. | Actions settings evidence and workflow review. |
| Environments and releases | Before publishing, use protected environments, restrict deployment branches, and require approval for release signing/publishing. Do not add release credentials to ordinary CI. | Environment rules and a dry-run release record. |
| Access management | Use least privilege; remove stale collaborators and deploy keys; require MFA for maintainers. Do not share owner credentials. | Quarterly access review record. |
| CODEOWNERS | Add only after an actual maintainer/reviewer roster and ownership areas are agreed. Do not invent reviewer identities. | Reviewed CODEOWNERS file and ownership confirmation. |

If a control is unavailable on the repository's current GitHub plan, record the limitation and an explicit compensating control rather than claiming it is enabled.

## 3. Pull-request and change-control requirements

1. Changes must be submitted through a pull request unless an owner-documented emergency exception applies.
2. Review the complete diff, not only the PR description.
3. Require successful automated checks for the exact proposed commit.
4. Review dependency additions, lockfile changes, workflow permissions, scripts, and generated artifacts as security-sensitive changes.
5. Do not merge a PR solely because CI passes. CI proves only the checks it actually ran.
6. Architecture changes affecting boot, storage, encryption, updates, privilege boundaries, or installation require an ADR or equivalent change record and explicit owner approval.
7. Never place credentials, recovery keys, signing private keys, personal data, or production tokens in source control, issue forms, logs, or artifacts.

## 4. CI/CD security requirements

- Use the minimum required `GITHUB_TOKEN` permissions; prefer `contents: read` for validation-only workflows.
- Pin external GitHub Actions to reviewed full commit SHAs. Record the upstream release/tag corresponding to the SHA.
- Set job timeouts and concurrency cancellation where appropriate.
- Do not execute untrusted pull-request code with write-capable tokens or access to secrets.
- Avoid `pull_request_target` for workflows that check out or execute untrusted PR content.
- Do not expose secrets to forked pull requests.
- Separate validation jobs from release/signing jobs.
- Do not use `workflow_dispatch` or repository variables as a substitute for an authorization boundary.
- Keep build logs useful but non-sensitive; redact credentials and personal data.
- Generate SBOMs and provenance for release artifacts once the image pipeline exists; verify signatures and checksums independently.
- Treat downloaded tools, package repositories, build scripts, and CI actions as supply-chain inputs.

## 5. Dependency security

- Keep Cargo.lock committed for application/workspace builds.
- Run dependency vulnerability review and license-policy checks in CI once the selected tools and versions are pinned and maintained.
- Review advisories, transitive dependencies, abandoned crates, duplicate versions, and license changes.
- Do not automatically merge dependency updates.
- For Git dependencies, require an immutable revision and documented justification.
- For third-party binary tools, record source, version, checksum/signature, and update procedure.
- Maintain an exception register for accepted vulnerabilities or licenses, with owner, rationale, compensating controls, and expiry/review date.

## 6. Vulnerability handling

- Do not ask reporters to publish exploit details in public issues.
- Prefer GitHub private vulnerability reporting when enabled.
- If private reporting is unavailable, follow the private contact path documented in SECURITY.md.
- Do not promise a response-time SLA until maintainers can support one.
- Triage by affected component, attack prerequisites, confidentiality/integrity/availability impact, exploitability, and available mitigation.
- Coordinate disclosure with upstream projects when the issue is in Fedora, Linux, KDE, or another dependency.
- Keep a private record of report status and remediation; publish only information approved for disclosure.

## 7. Verification cadence

| When | Review |
| --- | --- |
| Every PR | Diff, checks, dependencies, workflow permissions, secret exposure, test evidence. |
| Monthly during active development | Open Dependabot alerts, unresolved security issues, workflow failures, and exceptions. |
| Quarterly | Collaborators, deploy keys, branch rules, Actions permissions, secret-scanning status, dependency policy, and recovery contacts. |
| Before each release | Re-run all release gates; verify artifact checksum/signature, SBOM, provenance, vulnerability status, and rollback/recovery instructions. |
| After a security incident | Preserve evidence, rotate affected credentials, assess blast radius, document root cause, and track corrective actions. |

## 8. Current status and known limitations

At creation, this document does not assert that repository-level settings are configured. The project must separately verify the live GitHub settings and attach evidence.

The existing repository workflows and open pull requests are not proof that branch protection, secret scanning, push protection, Dependabot alerts, private vulnerability reporting, or access controls are enabled. These controls may require owner/admin permissions.

No CODEOWNERS file is prescribed until reviewer identities and ownership responsibilities are confirmed. No release signing or production secret is authorized by this baseline.

## 9. Owner verification record

Complete this record only after checking the live repository settings.

| Item | Status | Evidence / date |
| --- | --- | --- |
| Main branch ruleset | Not yet verified | Pending |
| Required CI checks | Not yet verified | Pending |
| Secret scanning | Not yet verified | Pending |
| Push protection | Not yet verified | Pending |
| Dependabot alerts | Not yet verified | Pending |
| Dependabot security updates | Not yet verified | Pending |
| Private vulnerability reporting | Not yet verified | Pending |
| Actions token permissions | Not yet verified | Pending |
| Collaborator and deploy-key review | Not yet verified | Pending |
| CODEOWNERS decision | Deferred until maintainers are confirmed | Pending |

## 10. Related documents

- [Security policy](../../SECURITY.md)
- [Engineering baseline](ENGINEERING_BASELINE.md)
- [Threat model](../../security/THREAT_MODEL.md)
- [Documentation validation policy](DOCUMENTATION_VALIDATION.md) (introduced on its pending pull request)
- [Master development roadmap](../roadmap/MASTER_ROADMAP.md)
