# ScorpionOS Code Review and Security Audit Standard

- Document ID: SCO-ENG-STD-001
- Version: 1.0
- Status: Proposed; becomes mandatory project practice when merged into `main`
- Applies to: all ScorpionOS source, build tooling, CI/CD, configuration, documentation, release artifacts, and operational procedures
- Review principle: evidence first; fail closed; no silent assumptions

## 1. Mandatory review outcomes

Every control and finding must receive exactly one status:

- **PASS** — the control is satisfied by current, reproducible, reviewable evidence tied to an exact commit, artifact, environment, and test where applicable.
- **FAIL** — a defect, policy violation, failed test, or unmet acceptance criterion is demonstrated.
- **NOT VERIFIED** — evidence is absent, stale, inaccessible, incomplete, or insufficient. NOT VERIFIED is never PASS.

Every review must end with one decision: **APPROVED**, **APPROVED WITH TRACKED NON-BLOCKING FINDINGS**, or **NOT APPROVED**. Merge is prohibited for NOT APPROVED reviews and for any unresolved Critical or High finding, unless a documented project-owner risk exception explicitly authorizes a different course. A risk exception cannot turn a failed security test into a pass.

## 2. Evidence and reproducibility requirements

1. Record repository, PR, source branch, target branch, exact head SHA, base SHA, review date, reviewer identity/type, scope, and tools/versions used.
2. Tie every CI result to the exact reviewed SHA. A green run on another commit is not evidence for the current head.
3. Distinguish workflow queued, in progress, success, failure, cancelled, skipped, and not present. Queued or skipped is not success.
4. Link test logs, artifact hashes, environment details, commands, and relevant source lines. Redact secrets and personal data.
5. Never infer a pass from a lack of alerts, absence of output, a successful syntax check, or a documentation claim.
6. Re-run checks after any code change; review the resulting new head, not the previous head.
7. Keep a finding open until remediation and retest evidence are recorded. Document accepted residual risk, owner, rationale, and expiry date.

## 3. Severity and remediation

- **Critical:** likely compromise of privileged execution, signing/release trust, user funds or sensitive data, systemic remote code execution, or destructive access to host data. Block merge and release; immediate containment.
- **High:** exploitable security weakness, privilege boundary failure, integrity loss, unsafe update/build path, data exposure, or a failed release acceptance gate. Block merge and release.
- **Medium:** meaningful defense-in-depth weakness, misconfiguration, incomplete validation, or material operational risk with bounded impact. Normally block merge when it affects a security boundary; otherwise require an owner, issue, and due date.
- **Low:** limited-impact defect, maintainability, clarity, or non-security quality issue. Track and fix according to priority.
- **Informational:** observation or improvement with no demonstrated defect.

Severity must reflect realistic impact, exploitability, prerequisites, exposure, and affected assets. Do not lower severity merely because exploitation has not yet been observed.

## 4. Secure coding and architecture review

Review all changed code and relevant call paths for:

- Explicit trust boundaries; treat all client input, files, network data, environment variables, and external tool output as untrusted.
- Authentication, authorization, least privilege, privilege transitions, and fail-closed behavior.
- Input validation, canonicalization, parsing ambiguity, type/range checks, integer overflow, path traversal, injection, unsafe deserialization, and resource exhaustion.
- Memory safety, concurrency, race conditions, error handling, cleanup, and safe failure behavior.
- Cryptographic algorithm selection, key generation, entropy, nonce/IV handling, key rotation, signature verification, and secret lifecycle.
- Sensitive-data minimization, secure logging, redaction, retention, and permissions.
- Dependency integrity, pinned versions, provenance, update strategy, and vulnerability exposure.
- API contracts, compatibility, and backend/client complementary validation.

For wallet or financial components, reject negative or malformed amounts, use bounded integer minor units or an explicitly justified decimal type, reject overflow and precision loss, bind authorization to transaction details, and never treat client-side checks as authoritative. Secrets, tokens, balances, and PII must not be stored in ordinary unencrypted client storage; use platform secure storage backed by hardware where available and document platform limitations.

## 5. Linux, OS, and build-system review

Review:

- Root execution scope, privilege minimization, sanitized environment, fixed executable paths, and safe command construction.
- Symlink/hardlink attacks, TOCTOU races, path canonicalization, ownership, modes, ACLs, special files, mount boundaries, and temporary-file safety.
- Package repositories, signature verification, keyring trust, snapshot pinning, package allowlists, maintainer scripts, hooks, and runtime versus build-time sources.
- Reproducible inputs, toolchain pinning, deterministic outputs, build provenance, artifact hashing, and independent rebuild comparisons.
- Bootloader/kernel/initramfs configuration, Secure Boot claims, firmware interactions, storage writes, and recovery behavior.
- Host isolation: no accidental access to host block devices, USB devices, firmware variables, or internal disks.
- Logging, evidence retention, cleanup, disk-space exhaustion, timeout, interruption, and partial-build behavior.

A script that audits sources after package retrieval does not prove that retrieval was safe. Verify effective sources and signature behavior during the build as well as the retained output.

## 6. CI/CD and supply-chain review

- Pin third-party GitHub Actions and reusable workflows to full immutable commit SHAs. Human-readable version comments may accompany pins but do not replace them.
- Verify each pin against the upstream repository and record the exact commit. Prefer upstream-verified release provenance/signatures; explicitly record when a release tag or commit is unsigned.
- Grant minimum workflow permissions at workflow/job scope; use read-only defaults where possible.
- Inspect event triggers, fork behavior, pull_request_target use, expression injection, artifact trust, cache poisoning, concurrency, and deployment gates.
- Use explicit timeouts and deterministic tool versions. Fail on missing test discovery and command/traversal failures.
- Require tests, static analysis, dependency/security scanning, and policy checks appropriate to changed code.
- Do not treat CodeQL as proof that the repository is vulnerability-free or that runtime behavior is safe.
- Verify secrets are not embedded in source, logs, artifacts, caches, or build metadata.

## 7. Privacy, anonymity, and forensic integrity

- No absolute anonymity, no-trace, amnesia, or forensic admissibility claims without narrowly scoped evidence; generally describe residual risks instead.
- Verify network policy, DNS behavior, leak prevention, service isolation, firewall defaults, and fail-closed behavior for each profile.
- Document Tor limitations, application-level identity leaks, metadata, traffic correlation, endpoint compromise, and unsupported application traffic.
- For evidence workflows, preserve acquisition provenance, timestamps, hashes, chain-of-custody events, read-only-first handling, and controlled export.
- Distinguish software read-only flags from hardware write blockers.
- Confirm profiles' shared kernel and privileged components; separate boot entries do not provide kernel isolation.
- Test that forensic tooling cannot silently bypass privacy routing or access networks contrary to policy.

## 8. Testing and verification

For each changed behavior, identify unit, integration, negative, regression, fuzz/property, static, and end-to-end tests as appropriate. Include failure-path tests, permission/path edge cases, malformed inputs, resource limits, interruption, and rollback/recovery.

For bootable image changes, required evidence includes:

1. Exact-source build in a disposable, supported VM.
2. Build logs, environment/tool versions, immutable package inputs, package manifest, provenance metadata, and SHA-256 artifact hash.
3. Independent clean second build with output comparison and documented non-deterministic differences.
4. BIOS/UEFI boot tests as applicable, including QEMU/OVMF evidence showing the kernel and expected live environment actually start.
5. Confirmation that no host disk, USB, or firmware was modified.
6. Hardware testing only after VM gates pass and with explicit owner approval for any destructive or firmware-affecting operation.

A file-format signature or bootloader menu alone does not prove successful OS boot.

## 9. Documentation and governance review

- Documentation must distinguish implemented, planned, experimental, deprecated, and unverified capabilities.
- Requirements, risks, tests, decisions, and work registers must be internally consistent and use unique stable identifiers.
- CSV/JSON/YAML and shell scripts must be parsed/validated with errors propagated; avoid process-substitution patterns that hide producer failures in security-sensitive discovery.
- Claims must link to evidence and current source revisions. Remove stale commit hashes, run IDs, and statuses.
- Record known limitations, residual risk, rollback, operator prerequisites, and exact safe operating boundaries.

## 10. Required review report template

Every review report must contain:

1. **Identity:** repository, PR, exact head/base SHAs, date, reviewer, scope.
2. **Decision:** APPROVED / APPROVED WITH TRACKED NON-BLOCKING FINDINGS / NOT APPROVED.
3. **CI matrix:** workflow, run ID, exact SHA, status, conclusion, link.
4. **Findings:** unique ID, severity, file/line, evidence, impact, exploitability, remediation, owner, status, retest.
5. **Control matrix:** PASS / FAIL / NOT VERIFIED for applicable controls.
6. **Tests:** commands, environment, results, logs/artifacts, and gaps.
7. **Residual risk:** explicit and bounded; include unverified areas.
8. **Merge/release gates:** each acceptance criterion and evidence reference.
9. **Re-review trigger:** changes or evidence that require another review.

## 11. Merge and release gates

Do not merge when any of the following apply:

- Current-head required checks are failing, pending, missing, or not tied to the exact head.
- Critical or High findings remain open.
- A security-sensitive build or test is not verified.
- Branch protection is weakened, bypassed, or not confirmed restored.
- The PR target branch, draft state, scope, or dependency assumptions are unclear.
- Required owner approval or human independent review is required but absent.
- An artifact's provenance, integrity, boot behavior, or required reproducibility is unverified.

Do not release a bootable OS image until the release-specific build, integrity, boot, security, and rollback acceptance criteria have passed. Mergeability reported by GitHub is a platform condition, not a security approval.

## 12. Reviewer operating rules

- Reviewers must inspect source and tests, not only PR descriptions or CI badges.
- Prefer small, auditable fixes with explicit error handling over clever shortcuts.
- Never suppress, fabricate, or waive a failing check to obtain a green result.
- Do not execute untrusted build scripts with host privileges or connect host disks to test VMs.
- Do not claim to have accessed a VM, run a command, inspected an artifact, or verified a control unless the action actually occurred and evidence is available.
- When a required environment or credential is unavailable, record NOT VERIFIED and identify the minimum safe access needed.
- Reassess all affected controls after a change; do not assume a local fix has no downstream impact.

## 13. Applicability

This standard is the default checklist for all future ScorpionOS reviews and audits. Review-specific checklists may add controls but may not silently remove or weaken applicable controls in this standard. Exceptions require a documented owner decision, rationale, scope, expiry, and compensating controls.
