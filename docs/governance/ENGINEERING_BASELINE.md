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

## Approved product direction (2026-12-30)

The owner approved the Tails-inspired, privacy-first live OS direction recorded in [ADR 0005](../decisions/0005-tails-inspired-live-privacy-architecture.md). The primary product is an amnesic live system with Tor-first fail-closed networking, no automatic internal-drive access, optional encrypted persistence disabled by default, and a curated defensive cybersecurity toolkit. This is a direction decision, not implementation or test evidence.

## Last recorded CI baseline

Commit: `a7a17fbeb2b062ddc0f6656c421f387a91ba7b23`

GitHub Actions runs: [Rust checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52884898584) and [documentation/governance checks](https://github.com/sudo-love-me/ScorpionOS/actions/runs/52884898574)

Observed result:
- `cargo fmt --all -- --check`: passed.
- `cargo clippy --workspace --all-targets -- -D warnings`: passed.
- `cargo test --workspace --locked`: passed.
- Rust toolchain: pinned to `1.101.0` in `rust-toolchain.toml` and installed explicitly by CI.

The documentation/governance workflow also passed Markdown-link and five-register validation, YAML parsing, and `bash -n` syntax validation of `scripts/build-live-image.sh`. These checks apply only to the recorded commit and their defined scope. They do not establish successful Debian image generation, UEFI boot, hardware compatibility, encryption, installer safety, or runtime security-control readiness.

## Repository security controls

The active `ScorpionOS Protected Branches` ruleset (verified 2026-12-31) targets `main` and `architecture/tails-inspired-live-privacy-pivot`. It blocks deletion and force-pushes, requires pull requests, requires the Rust and documentation CI checks with strict up-to-date status, and requires CodeQL scanning with high-or-higher security alerts and error-level alert thresholds. No bypass actors are configured.

The pull-request rule currently requires zero approving reviews. This avoids a self-approval deadlock for the single-owner project, but it does not enforce an independent reviewer. The project owner must inspect the complete diff and evidence before deciding whether to merge. The ruleset is an enforcement control, not evidence that a particular change is safe.

A CodeQL workflow has now been added for Rust source and GitHub Actions workflows. Its first successful scan and uploaded results are still pending; do not treat the workflow file itself as completed security verification.

## Open controls

- Verify GitHub secret scanning and push protection; the available repository read interface did not expose these settings.
- Verify that Dependabot vulnerability alerts and security updates are enabled in repository settings; Cargo and GitHub Actions update schedules are configured.
- Pin the Debian package repository state to an immutable snapshot before claiming reproducibility; the current `trixie` suite is moving even though resolved package versions are recorded.
- Run the current guarded build, perform a second-build comparison, and complete QEMU/OVMF verification in a disposable VM before considering the builder proposal accepted.
- Keep hardware compatibility, amnesia, no-host-write behavior, Tor enforcement, persistence, and runtime security controls marked unimplemented or unverified until their tests pass.

## Change control

Changes to architecture, boot flow, storage layout, encryption, update trust, privilege boundaries, or installer disk operations require a reviewable change record and explicit project-owner approval before destructive execution.
