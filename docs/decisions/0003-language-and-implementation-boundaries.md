# ADR 0003: Language and implementation boundaries

- **Status:** Accepted
- **Date:** 2026-12-30
- **Decision owner:** ScorpionOS project owner
- **Implementation owner:** ScorpionOS engineering
- **Related:** [ADR 0002: Rust-first, not Rust-only](0002-rust-scope.md); [Language Strategy](../architecture/language-strategy.md)

## Context

ScorpionOS is planned as a Fedora-based Linux distribution using the supported Linux kernel, KDE Plasma on Wayland, systemd, NetworkManager, and established upstream components. It needs a clear language policy for new code without sacrificing Linux hardware support, desktop maturity, compatibility, or maintainability.

Rust offers useful memory-safety properties for new ScorpionOS-owned services and utilities. However, the Linux kernel and driver ecosystem, KDE/Qt desktop, firmware interfaces, and mature upstream infrastructure use multiple languages. A Rust-only requirement would force broad rewrites, create long-term maintenance burden, and increase platform risk.

## Decision

Adopt the **Rust-first, Linux-compatible, C/C++ interoperable** strategy.

- **Rust:** Preferred for new ScorpionOS-owned services, utilities, validation libraries, security tools, hardware inventory, and update verification where appropriate.
- **C:** Retain for the Linux kernel, drivers, firmware interfaces, and mature upstream low-level infrastructure.
- **x86-64 Assembly:** Minimal architecture-specific boot or CPU operations only where necessary.
- **C++:** Retain for KDE Plasma, Qt, and mature components whose upstream implementations use it.
- **QML:** Declarative KDE/Qt interface composition and desktop UI.
- **JavaScript:** Limited to UI behavior and application integration; never a privileged security authority.
- **Bash:** Controlled build, installation orchestration, maintenance, and recovery scripts with strict validation and fail-safe behavior.
- **Python:** Development tooling, tests, image-build helpers, and non-privileged automation.

Application languages and compatibility runtimes are separate from OS implementation languages. Native C/C++/Rust, Qt/QML, web technologies, and Python applications may be supported through suitable packaging. C#/.NET and Android compatibility require feasibility evaluation. Wine/Proton may support selected Windows applications; universal compatibility is not promised.

Safe Rust is the default. Unsafe Rust remains forbidden in the initial workspace. Any exception requires a separate ADR and review. Existing upstream components must not be rewritten solely to increase Rust usage.

The detailed roles, security rules, alternatives, and implementation checklist are in the [Language Strategy](../architecture/language-strategy.md).

## Options considered

### 1. Rust-only
**Advantages:** Maximizes Rust use in new and rewritten components and can reduce some memory-safety risks.  
**Disadvantages:** Conflicts with the existing kernel, drivers, KDE/Qt, and mature upstream infrastructure without costly rewrites; increases scope and compatibility risk.  
**Outcome:** Rejected.

### 2. C/C++-first
**Advantages:** Aligns with much of the existing Linux and KDE/Qt ecosystem and APIs.  
**Disadvantages:** Makes C/C++ the default for new ScorpionOS-owned services despite Rust being a better fit for many new memory-sensitive components.  
**Outcome:** Rejected as the default for new ScorpionOS services.

### 3. Rust-first with upstream interoperability
**Advantages:** Uses Rust for new owned components where appropriate while retaining mature upstream kernel, driver, desktop, and platform components.  
**Disadvantages:** Requires multiple toolchains, cross-language interface contracts, and disciplined security review.  
**Outcome:** Accepted.

## Consequences

### Positive
- New ScorpionOS-owned system services and utilities have a clear Rust preference.
- Mature Linux and KDE/Qt components and their hardware ecosystem are retained.
- Privileged operations remain in narrowly scoped services rather than UI code.
- Build and test automation can use practical languages without making those runtimes privileged authorities.

### Negative and residual risks
- Multiple languages increase build and maintenance complexity.
- C/C++ components and FFI remain part of the attack surface.
- Rust support and maturity in upstream kernel subsystems must be evaluated individually.
- Application runtime support does not guarantee compatibility or security.
- Memory safety does not replace authorization, input validation, threat modeling, or testing.

## Required follow-up

1. Maintain the [Language Strategy](../architecture/language-strategy.md).
2. Apply the policy to new subsystem designs and code reviews.
3. Keep unsafe Rust forbidden in the initial workspace.
4. Require documented ownership, lifetime, error, and validation contracts at FFI boundaries.
5. Add appropriate format, lint, test, and static-analysis checks for each language.
6. Review dependency provenance, vulnerabilities, and licenses before introducing dependencies.
7. Record future exceptions or material changes as new ADRs.
