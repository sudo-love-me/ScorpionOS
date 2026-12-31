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

## Acceptance principles

1. A task is complete only when its stated acceptance criteria have evidence.
2. A successful compile or CI run does not establish runtime correctness or security.
3. AI-generated changes require review of the complete diff, tests, dependencies, and documentation by the project owner.
4. No secrets, private keys, recovery keys, credentials, or personal data may be committed.
5. High-impact changes require a documented rollback or recovery procedure.
6. The internal ThinkPad SSD must not be modified during development validation.

## Approved product direction (2026-12-30)\n\nThe owner approved the Tails-inspired, privacy-first live OS direction recorded in [ADR 0005](../decisions/0005-tails-inspired-live-privacy-architecture.md). The primary product is an amnesic live system with Tor-first fail-closed networking, no automatic internal-drive access, optional encrypted persistence disabled by default, and a curated defensive cybersecurity toolkit. This is a direction decision, not implementation or test evidence.\n\n## Current verified baseline

Commit: `59af47a0bd7c9bf84ab27914e04ce0f40c91f95b`

GitHub Actions runs: [Rust checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52882498367) and [documentation/governance checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52882498371)

Observed result:
- `cargo fmt --all -- --check`: passed.
- `cargo clippy --workspace --all-targets -- -D warnings`: passed.
- `cargo test --workspace --locked`: passed.

The documentation/governance workflow also passed Markdown-link and register validation, YAML parsing, and `bash -n` syntax validation of `scripts/build-live-image.sh`. These checks apply only to the recorded commit and their defined scope. They do not establish successful Debian image generation, UEFI boot, hardware compatibility, encryption, installer safety, or runtime security-control readiness.

## Open controls

- Add dependency vulnerability and license policy enforcement.
- Enable and verify GitHub secret scanning and push protection where available.
- Configure Dependabot for Cargo and GitHub Actions.
- Configure protected-branch rules requiring successful checks and human approval.
- Establish a reproducible local build environment and capture its exact tool versions.
- Establish image-build, VM-boot, and hardware test procedures before producing or installing an image.

## Change control

Changes to architecture, boot flow, storage layout, encryption, update trust, privilege boundaries, or installer disk operations require a reviewable change record and explicit project-owner approval before destructive execution.
