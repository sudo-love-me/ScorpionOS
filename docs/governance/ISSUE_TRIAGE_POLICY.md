# ScorpionOS issue triage policy

**Status:** Active project process  
**Scope:** Public GitHub issues and internal engineering work tracked through the repository  
**Owner:** ScorpionOS project owner  
**Related:** [Engineering baseline](ENGINEERING_BASELINE.md), [Requirements register](../requirements/requirements.csv), [Risk register](../security/RISK_REGISTER.csv), [Test register](../verification/TEST_REGISTER.csv), [Security policy](../../SECURITY.md)

## 1. Purpose

Issues are work records, not proof that a capability is implemented or verified. Each accepted issue must have a clear next action and, where applicable, links to requirements, risks, architecture decisions, pull requests, and test evidence.

## 2. Intake and classification

Use the repository issue forms for defects, feature proposals, research tasks, and defensive security-review planning. Blank issues are disabled to keep intake structured.

Triage each issue for:

- **Type:** bug, feature, research, security review, or maintenance.
- **Priority:** critical, high, medium, or low, based on documented user, security, reliability, and schedule impact.
- **Area:** the affected subsystem, such as build, boot, kernel, storage, networking, desktop, security, or documentation.
- **State:** backlog, ready, in progress, testing, review, blocked, or done.
- **Next action:** one concrete action and the dependency or evidence needed to complete it.

The repository currently has a limited set of labels. Until the owner authorizes and creates a complete label taxonomy, use only existing labels and record priority, area, and state in the issue body. Do not assume a label exists.

## 3. Security and privacy handling

- Never request or publish passwords, tokens, private keys, recovery keys, personal data, or production secrets.
- Do not use public issues to disclose suspected vulnerabilities, exploit details, or sensitive logs.
- Direct suspected vulnerability reports to the private process described in [SECURITY.md](../../SECURITY.md).
- The security-review issue form is for planning authorized defensive review work only; it is not a vulnerability disclosure channel.
- Remove sensitive values from logs and test evidence before attaching them.

## 4. Traceability

For accepted work, link the relevant requirement ID, risk ID, ADR, test ID, and pull request when those records exist. Add or update the corresponding register as part of the pull request. Do not invent identifiers, test results, approvals, or evidence.

## 5. Completion criteria

An issue may be closed only when its acceptance criteria are met and the relevant evidence is linked. A merged pull request or successful compile alone does not prove that runtime behaviour is correct. If implementation exists but verification is incomplete, keep the work open or explicitly mark it as awaiting verification.

## 6. Owner approval

The project owner approves scope changes, architectural decisions, security-sensitive changes, and destructive operations. Contributors and automation may propose or implement changes within approved scope but must not self-approve their own work.

## 7. Review cadence

Review untriaged and blocked issues at each project milestone. At least quarterly, review stale issues, priorities, labels, access, and whether the intake process remains proportionate to project risk.
