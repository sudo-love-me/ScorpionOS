# Contributing to ScorpionOS

Thank you for considering a contribution.

## Current project status

ScorpionOS is pre-alpha. Architecture and interfaces may change. Please open
an issue to discuss substantial features or architectural changes before
submitting a large implementation.

## Development requirements

Use the stable Rust toolchain declared in rust-toolchain.toml. Run:

    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets -- -D warnings
    cargo test --workspace

Keep changes focused and easy to review. Add tests for new validation and
behavior. Document public APIs and security assumptions.

## Security-sensitive changes

Do not introduce privileged operations, disk writes, credential handling,
network listeners, or firmware modification without an approved design and
threat-model update. Do not add secrets or personal data to source control,
tests, logs, screenshots, or issue reports.

## Dependencies

Prefer the standard library when practical. Explain new dependencies, check
their maintenance and security history, and verify license compatibility.
Avoid wildcard dependency versions.

## Pull requests

Describe the problem, solution, testing performed, and any security or
compatibility impact. Do not claim hardware support based only on VM tests.
