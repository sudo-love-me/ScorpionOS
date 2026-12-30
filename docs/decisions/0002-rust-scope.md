# ADR 0002: Rust-first, not Rust-only

- **Status:** Proposed
- **Date:** 2026-12-30

## Context

Rust can reduce memory-safety risks in new system components, but mature
kernel, driver, desktop, and distribution components already exist in other
languages and have established maintenance ecosystems.

## Decision

Prefer Rust for new ScorpionOS-owned services, utilities, and validation
libraries when technically appropriate. Do not rewrite mature upstream
components solely to increase Rust usage. Keep unsafe Rust forbidden in the
initial workspace; any future exception requires a separately reviewed ADR.

## Consequences

This uses Rust where it provides value while retaining mature upstream
components. It does not make the whole operating system memory-safe; C/C++
components and FFI boundaries remain part of the threat model.
