# ADR 0002: Rust-first, not Rust-only

- **Status:** Accepted
- **Date:** 2026-12-30
- **Decision owner:** ScorpionOS project owner
- **Related:** [ADR 0003: Language and implementation boundaries](0003-language-and-implementation-boundaries.md)

## Context

Rust can reduce memory-safety risks in new system components, but mature kernel, driver, desktop, and distribution components already exist in other languages and have established maintenance ecosystems. ScorpionOS must preserve Linux hardware support and upstream maintainability while choosing an appropriate language for new project-owned code.

## Decision

Prefer Rust for new ScorpionOS-owned system services, utilities, validation libraries, and security-sensitive components when technically appropriate. ScorpionOS is not Rust-only. Do not rewrite mature upstream components solely to increase Rust usage.

Keep unsafe Rust forbidden in the initial workspace. Any future exception requires a separately reviewed ADR with a narrow scope, documented safety invariants, and tests.

The detailed language roles and boundaries are defined in [ADR 0003](0003-language-and-implementation-boundaries.md) and the [Language Strategy](../architecture/language-strategy.md).

## Consequences

Rust is used where it provides value while mature upstream components remain in their established languages. This does not make the whole operating system memory-safe; C/C++ components and FFI boundaries remain part of the threat model. Multiple languages also require explicit interface contracts, appropriate tooling, and consistent security review.
