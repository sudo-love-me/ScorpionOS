# ScorpionOS Engineering Baseline

- Document ID: GOV-BASE-001
- Status: Draft
- Owner: Project owner
- Approver: Project owner
- Created: 2026-12-30
- Updated: 2026-12-31

## Purpose

Define the minimum evidence required before ScorpionOS advances from its Rust workspace foundation to a Debian-based, privacy-first live image.

## Authoritative records

- Source code and accepted engineering documents: this Git repository.
- Work tracking: GitHub Issues and Pull Requests.
- Automated verification: GitHub Actions runs attached to exact commits.
- Architecture decisions: `docs/decisions/`.
- Phase plans: `docs/roadmap/`.
- Independent technical review record: [PR #11 technical review](../reviews/PR-11-TECHNICAL-REVIEW.md).

## Acceptance principles

1. A task is complete only when its stated acceptance criteria have evidence.
2. A successful compile or CI run does not establish runtime correctness or security.
3. AI-generated changes require review of the complete diff, tests, dependencies, and documentation by the project owner.
4. No secrets, private keys, recovery keys, credentials, or personal data may be committed.
5. High-impact changes require a documented rollback or recovery procedure.
6. The internal ThinkPad SSD must not be modified during development validation.

## Approved product direction (2026-12-30)

The owner approved the Tails-inspired, privacy-first live OS direction recorded in [ADR 0005](../decisions/0005-tails-inspired-live-privacy-architecture.md). The primary product is an amnesic live system with Tor-first fail-closed networking, no automatic internal-drive access, optional encrypted persistence disabled by default, and a curated defensive cybersecurity toolkit. This is a direction decision, not implementation or test evidence.

## Approved three-mode product identity (2026-12-31)

The owner approved [ADR 0007 — Three-Mode ScorpionOS Product Architecture](../decisions/0007-three-mode-product-architecture.md). The product has three intended boot profiles: **INVESTIGATOR** (authorized forensics and evidence integrity), **CLANDESTINE** (privacy-focused computing with Tor-protected supported traffic or blocking), and **ASSASSIN** (controlled hybrid workflow; forensic tools network-denied by default and approved research applications use the protected route). The [Three-Mode Product and Engineering Plan](../roadmap/SCORPIONOS_THREE_MODE_PLAN.md) is the planning baseline. These profiles are not implemented. Initial profiles share a kernel and privileged foundation; separate boot entries do not constitute kernel isolation. Runtime mode implementation is sequenced after successful current ISO build, second-build comparison, and QEMU/OVMF UEFI verification.

## Approved three-mode product identity (2026-12-31)

The owner approved [ADR 0007 — Three-Mode ScorpionOS Product Architecture](../decisions/0007-three-mode-product-architecture.md). The product has three intended boot profiles: **INVESTIGATOR** (authorized forensics and evidence integrity), **CLANDESTINE** (privacy-focused computing with Tor-protected supported traffic or blocking), and **ASSASSIN** (controlled hybrid workflow; forensic tools network-denied by default and approved research applications use the protected route). The [Three-Mode Product and Engineering Plan](../roadmap/SCORPIONOS_THREE_MODE_PLAN.md) is the planning baseline. These profiles are not implemented. Initial profiles share a kernel and privileged foundation; separate boot entries do not constitute kernel isolation. Runtime mode implementation is sequenced after successful current ISO build, second-build comparison, and QEMU/OVMF UEFI verification.

## Current CI and security-analysis evidence

Latest verified PR head: `187ea98ab79670f83ea508b9c6baec3e3d8ef376`.

- [Rust checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312406): passed.
- [Documentation and governance checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312399): passed, including the shell regression suites for snapshot inputs, build configuration, and APT source auditing.
- [CodeQL security analysis](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52950312381): passed for the configured Rust and GitHub Actions analyses.

These results verify configured CI execution on the recorded commit only. They do not establish a successful Debian ISO build, reproducibility, UEFI boot, or absence of all vulnerabilities.

The CodeQL workflow completed successfully, including its analysis/upload action. This records successful execution of the configured scan, not a claim that the repository is vulnerability-free. Review and triage of any reported alerts remains a separate security task. These CI checks do not execute the Debian image build or establish successful UEFI boot, hardware compatibility, encryption, installer safety, or runtime privacy controls.

## Independent technical review — PR #11

The independent technical review record is [REV-SCO-PR-011](../reviews/PR-11-TECHNICAL-REVIEW.md), reviewed at head `187ea98ab79670f83ea508b9c6baec3e3d8ef376`. Decision: **not approved for merge**.

The prior concern about `--mirror-binary*` using official Debian runtime mirrors has been withdrawn after checking Debian live-build semantics: these options configure runtime APT mirrors in the finished image; bootstrap/chroot options govern build-time package retrieval. No code change is warranted for that configuration.

Material open blockers remain: (1) the current guarded ISO build has not been executed with complete evidence, (2) a second clean build comparison has not been performed, and (3) a current artifact has not completed a conclusive QEMU/OVMF UEFI boot. Repository secret-scanning/push-protection and Dependabot settings also remain unverified. See the review record for scope, evidence, and required closure criteria.

## Repository security controls

The active `ScorpionOS Protected Branches` ruleset (verified 2026-12-31) targets `main` and `architecture/tails-inspired-live-privacy-pivot`. It blocks deletion and force-pushes, requires pull requests, requires the Rust and documentation CI checks with strict up-to-date status, and requires CodeQL scanning with high-or-higher security alerts and error-level alert thresholds. No bypass actors are configured.

The pull-request rule currently requires zero approving reviews. This avoids a self-approval deadlock for the single-owner project, but it does not enforce an independent reviewer. The project owner must inspect the complete diff and evidence before deciding whether to merge. The ruleset is an enforcement control, not evidence that a particular change is safe.

## Open controls

- Verify GitHub secret scanning and push protection; the available repository read interface did not expose these settings.
- Verify that Dependabot vulnerability alerts and security updates are enabled in repository settings; Cargo and GitHub Actions update schedules are configured.
- Add a dependency vulnerability and license policy before accepting third-party Rust crates or other new dependencies. The current workspace manifests contain only internal path dependencies; this does not remove the need to review third-party GitHub Actions and future dependency additions.
- Keep Debian package build inputs pinned to validated immutable snapshots; runtime APT mirrors in the final image are intentionally official moving Debian endpoints and are not build-time package inputs.
- Run the current guarded build, perform a second-build comparison, and complete QEMU/OVMF verification in a disposable VM before considering the builder proposal accepted.
- Keep hardware compatibility, amnesia, no-host-write behavior, Tor enforcement, persistence, and runtime security controls marked unimplemented or unverified until their tests pass.

## Change control

Changes to architecture, boot flow, storage layout, encryption, update trust, privilege boundaries, or installer disk operations require a reviewable change record and explicit project-owner approval before destructive execution.
