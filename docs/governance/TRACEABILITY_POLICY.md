# Requirements traceability policy

**Status:** Proposed for owner review  
**Scope:** ScorpionOS requirements, risks, architecture decisions, implementation changes, tests, and evidence  
**Related records:** [Requirements register](../requirements/requirements.csv), [Traceability matrix](../requirements/REQUIREMENTS_TRACEABILITY_MATRIX.csv), [Test register](../verification/TEST_REGISTER.csv), [Risk register](../security/RISK_REGISTER.csv), [Master roadmap](../roadmap/MASTER_ROADMAP.md)

## 1. Purpose

Traceability prevents a plan, code change, or successful build from being mistaken for a verified operating-system capability. Each requirement must have a durable path from its source and design rationale to implementation and verification evidence.

## 2. Required links

For every requirement, the matrix records:

1. Requirement ID and title from the requirements register.
2. Source phase or governance source.
3. Relevant architecture decision record (ADR), or an explicit statement that no ADR is required.
4. Implementation location, or a clear not-yet-implemented statement.
5. Related risk IDs where applicable.
6. Verification method and test IDs.
7. Evidence links tied to exact commits or workflow runs.
8. Separate implementation and verification statuses.

Do not invent ADRs, risks, commits, tests, approvals, or results. If a relationship is not applicable, state why rather than leaving an ambiguous blank.

## 3. Status vocabulary

Use statuses consistently:

- **Draft:** requirement or work has not yet been approved or implemented.
- **Proposed:** awaiting owner decision.
- **Implemented:** implementation exists, but this does not imply successful verification.
- **Implemented - PR open:** implementation is on an unmerged pull request.
- **Passed:** the named test passed on the exact recorded commit and environment.
- **Not run:** no execution evidence exists.
- **Pending review:** evidence exists but the required reviewer has not accepted it.
- **Blocked:** a named dependency prevents progress.

Never promote a requirement to verified solely because a pull request is mergeable or a CI workflow passed unrelated checks.

## 4. Change control

At each pull request:

- Add or update requirement rows affected by the change.
- Update the traceability matrix and test register when evidence or status changes.
- Link exact PRs, commits, workflow runs, and test artifacts.
- Update the risk register when a risk is introduced, changed, mitigated, or accepted.
- Keep the matrix and registers in the same pull request as the implementation where practical.

At each milestone, review all high-priority requirements and unresolved risks. Before release, no critical/high requirement may be represented as complete without accepted evidence or a documented owner-approved exception.

## 5. Evidence quality

Evidence must be reproducible and specific. A CI record includes the workflow URL, exact commit SHA, environment, commands or named steps, and result. A VM or hardware test must additionally record the image identity, virtual/hardware configuration, relevant logs, and whether host storage was exposed.

A test that has not run must say **Not run**. A PR-branch result must not be described as a post-merge main-branch result. Do not attach secrets, recovery keys, credentials, or unnecessary personal data.

## 6. Current limitations

The current matrix is an initial traceability baseline, not proof of end-to-end OS readiness. The bootable image, QEMU/OVMF test, live USB, and hardware inventory remain unimplemented or unverified. The device-test readiness threshold is an engineering estimate gate, not statistical evidence of a 90% success rate. Physical device operations remain owner-approval gated.
