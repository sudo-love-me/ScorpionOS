# Phase 01 — Development Foundation and Engineering Quality

**Status:** Initial repository and Rust workspace created; execution validation pending  
**Depends on:** Phase 00  
**Exit gate:** Reproducible developer setup, green CI, tested quality gates, dependency/license policy.

## Work packages
1. Repository structure, branching, code review, commit conventions, issue templates.
2. Rust stable toolchain, formatting, Clippy, tests, documentation tests, workspace lint policy.
3. CI: least-privilege token permissions, pinned third-party actions, locked dependencies, artifact retention limits.
4. Dependency governance: minimal dependencies, advisory database checks, license allowlist/review, provenance and update cadence.
5. Build security: isolated builds, no secrets in logs/artifacts, pinned toolchains, checksums/signatures.
6. Testing: unit, integration, property-based, fuzzing for parsers and security boundaries.
7. Static analysis and secret scanning; SBOM generation once dependencies and images exist.
8. Contributor documentation and security reporting workflow.

## Initial repository work
The Rust workspace and foundational crates have been created. Their existence is not proof that the code compiles or CI passes. First action is to run CI and fix all failures before adding more implementation.

## Owner approvals
- Changes to license strategy or third-party code inclusion.
- Any CI workflow that needs write permissions, signing secrets, or external publishing credentials.
- New dependency with broad native/system access or weak maintenance.

## Acceptance criteria
- Clean formatting, Clippy, tests, and locked builds in CI.
- Dependency and license inventory generated and reviewed.
- No secrets embedded in source or logs.
- Reproducible local developer setup instructions validated by a fresh environment.
