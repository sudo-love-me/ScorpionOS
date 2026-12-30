# ADR 0003: Adopt a Rust-first, Linux-compatible, C/C++-interoperable language strategy

- **Status:** Accepted
- **Date:** 2026-12-30
- **Decision owner:** Project owner
- **Implementation owner:** ScorpionOS engineering
- **Related decisions:** ADR 0001 (Fedora platform foundation), ADR 0002 (Rust scope)

## Context

ScorpionOS is a Fedora-based operating system built on the upstream Linux kernel and established desktop infrastructure. The project needs a consistent language policy for new code without creating unnecessary rewrites, fragmenting upstream integration, or confusing the language used to build ScorpionOS with the languages supported by applications.

Rust is a strong default for new ScorpionOS-owned system utilities and services where its safety and maintainability benefits are material. However, the Linux kernel, drivers, KDE Plasma, Qt, and other mature components use established languages and interfaces. ScorpionOS must remain interoperable with this ecosystem.

The project also needs a clear boundary between privileged system code and user-interface code. A UI language must never become the authority for privileged operations.

## Decision

Adopt the strategy:

> **Rust-first, Linux-compatible, C/C++-interoperable.**

Use the following language roles:

| Language | Approved role | Guardrails |
|---|---|---|
| **Rust** | Primary language for new ScorpionOS-owned system services, utilities, validation libraries, hardware inventory, update-verification tooling, and security-sensitive components where suitable. | Safe Rust by default. Keep unsafe Rust forbidden in the initial workspace. Any future unsafe exception requires a narrowly scoped design, justification, tests, and separate review/approval. |
| **C** | Linux kernel, upstream drivers, firmware interfaces, and mature low-level infrastructure where C is the established interface. | Prefer maintained upstream implementations. New ScorpionOS-owned C requires a documented reason, strict input validation, static analysis, and memory-safety review. |
| **C++** | KDE Plasma, Qt, and existing desktop/system components that are already implemented in C++. | Integrate and extend through supported upstream APIs. Do not rewrite mature components solely to change language. |
| **QML** | Declarative UI for Qt/KDE-based ScorpionOS shell, settings, controls, and visual components. | Presentation and interaction only; not a security boundary or privileged authorization authority. |
| **JavaScript** | Limited QML behavior and UI/application integration where supported by Qt/KDE. | Treat UI input and state as untrusted. Never embed secrets or make security decisions solely in JavaScript. |
| **x86-64 Assembly** | Minimal CPU/boot-specific or architecture-specific code only where a higher-level language or existing upstream interface cannot reasonably meet the requirement. | Keep small, documented, architecture-gated, and reviewed. Prefer upstream implementations. |
| **Bash** | Controlled build, development, installation orchestration, and recovery scripts. | Strict input validation, quoted arguments, explicit error handling, safe defaults, and no implicit destructive operations. |
| **Python** | Development tooling, test harnesses, image-build helpers, and non-privileged automation. | Not the default for privileged long-running services. Pin and review dependencies; do not place secrets in scripts or logs. |

### Application compatibility is a separate concern

ScorpionOS may support applications written in C, C++, Rust, Qt/QML, JavaScript/TypeScript, Python, and other runtimes when the required runtime and packaging are available and tested. C#/.NET and Android application compatibility may be evaluated as separate workstreams. Windows application compatibility may use Wine/Proton/Bottles where suitable.

Supporting a language or runtime does not guarantee that every application written in it will work. Compatibility must be measured and documented per application or compatibility tier.

## Security and engineering constraints

1. The frontend, desktop shell, scripts, plugins, and application processes are untrusted inputs to privileged system services.
2. Privileged operations must be exposed through narrow system services with explicit authorization, independent validation, least privilege, and auditable non-PII outcomes.
3. UI code must not hold credentials, private keys, signing secrets, or other privileged secrets.
4. Validate all external input at trust boundaries, including type, range, length, encoding, and semantic constraints. Reject malformed or out-of-range values.
5. Handle errors explicitly and fail safely. Avoid silent fallback behavior for security-sensitive operations.
6. Use structured diagnostics that exclude secrets and unnecessary personal data.
7. Review FFI boundaries between Rust and C/C++ for ownership, lifetime, aliasing, panic/exception propagation, and error translation.
8. Do not rewrite mature upstream components solely to increase Rust adoption.
9. Keep build tools and scripting languages outside the trusted runtime path unless a separately reviewed design justifies their inclusion.
10. Language choice does not replace threat modeling, code review, testing, dependency governance, or runtime isolation.

## Options considered

### Rust-only operating system implementation

**Advantages:** A more uniform language and memory-safety model for newly written code.

**Disadvantages:** Incompatible with the practical reality of the upstream Linux kernel, drivers, KDE/Qt ecosystem, and existing mature components. It would force costly rewrites and create avoidable maintenance and compatibility risks.

**Disposition:** Rejected.

### Rust-first with upstream C/C++ and Qt/QML interoperability

**Advantages:** Applies Rust where it offers meaningful benefits while retaining mature kernel, driver, and desktop infrastructure. Keeps the project aligned with Fedora and KDE.

**Disadvantages:** Requires careful review of FFI and mixed-language boundaries; C/C++ components retain memory-safety risks.

**Disposition:** Accepted.

### Use C/C++ as the default for all new system components

**Advantages:** Familiar integration with much of the Linux desktop and system ecosystem.

**Disadvantages:** Does not use Rust's memory-safety advantages for suitable new ScorpionOS-owned components.

**Disposition:** Rejected as the default; C/C++ remain valid when technically justified.

## Consequences

### Positive

- Establishes a consistent default for new ScorpionOS-owned system code.
- Preserves compatibility with Fedora, Linux, KDE Plasma, and Qt.
- Avoids unnecessary rewrites of mature upstream software.
- Separates privileged system authority from presentation and scripting layers.
- Gives contributors a documented basis for language selection and review.

### Negative and residual risks

- Mixed-language systems require explicit FFI contracts and additional testing.
- Existing C/C++ dependencies continue to require memory-safety and supply-chain controls.
- Rust does not prevent logic errors, authorization mistakes, unsafe dependency behavior, or compromised build inputs.
- Multiple languages increase tooling and contributor onboarding requirements.

## Implementation and follow-up

1. Update the engineering baseline and contributor guidance to reference this ADR.
2. Update architecture documents to distinguish ScorpionOS-owned Rust components from upstream C/C++ and Qt/QML components.
3. Update phase roadmaps and acceptance criteria so language selection is evidence-based rather than a blanket mandate.
4. Record language and FFI choices for each new privileged component in its design review.
5. Keep the initial Rust workspace's `unsafe_code = "forbid"` policy. Any change requires a separate owner-reviewed decision.
6. Add or extend CI checks only when the corresponding language/toolchain is actually introduced.
7. Keep application runtime support and compatibility testing separate from the OS implementation language policy.

## Review triggers

Revisit this decision if the upstream platform changes materially, Rust support in a required upstream subsystem becomes production-ready and relevant, a new ScorpionOS component has a compelling alternative-language requirement, or security evidence shows the current boundaries are inadequate.
