# ScorpionOS language strategy

**Status:** Accepted owner decision — Phase 0  
**Related decision:** [ADR 0003: Language and implementation boundaries](../decisions/0003-language-and-implementation-boundaries.md)

## 1. Decision

ScorpionOS adopts a **Rust-first, Linux-compatible, C/C++ interoperable** implementation strategy. Rust is preferred for new ScorpionOS-owned system services, utilities, validation libraries, and security-sensitive components where technically appropriate. ScorpionOS is not Rust-only; mature upstream components remain in their established languages unless a separately justified migration is approved.

| Language | Intended role | Security boundary |
|---|---|---|
| **Rust** | New ScorpionOS-owned services, utilities, configuration/input validation, hardware inventory, update verification, security tools | Safe Rust by default. Unsafe code and FFI require narrow scope, written justification, and review. |
| **C** | Linux kernel, drivers, firmware interfaces, mature low-level upstream infrastructure | Retain maintained upstream code. New ScorpionOS C requires a concrete platform/interoperability reason and security review. |
| **x86-64 Assembly** | Minimal boot/CPU-specific operations where higher-level code cannot meet the requirement | Small, isolated, documented, architecture-specific, independently reviewed. |
| **C++** | KDE Plasma, Qt, and mature native components | Prefer upstream implementations over unnecessary rewrites; apply secure coding and memory-safety analysis. |
| **QML** | Declarative desktop UI, settings, shell surfaces, Qt/KDE interaction layout | UI is untrusted and never authorizes privileged operations. |
| **JavaScript** | Limited QML behavior and application/UI integration | No security authority, secrets, or direct privileged operations. Validate at service boundaries. |
| **Bash** | Controlled build, installation orchestration, maintenance, recovery scripts | Strict validation, quoted arguments, explicit errors, safe temporary files, fail-closed behavior; no hidden destructive defaults. |
| **Python** | Developer tools, test harnesses, image-build helpers, non-privileged automation | Not the default for privileged long-running services. Pin/review dependencies, validate inputs, handle errors. |

These are implementation roles, not a promise that every upstream component or application uses these languages.

## 2. System layers

### Platform and kernel
Use the supported Fedora Linux kernel and its driver ecosystem. Kernel and driver work follows upstream practices, predominantly C, with Rust where the relevant upstream subsystem supports it. Do not fork or rewrite the kernel merely to make it Rust-only. Assembly is allowed only for necessary low-level operations.

### ScorpionOS-owned privileged services
Rust is the default for new privileged ScorpionOS-owned services when dependencies, APIs, and operational requirements support it. Each service must:
- Expose a narrow, documented interface and independently authorize callers; the UI is not an authority.
- Validate input type, length, range, encoding, and semantic constraints.
- Reject malformed requests and fail closed on authorization or validation errors.
- Use least privilege; avoid broad shell execution.
- Never expose secrets through arguments, environment variables, logs, or crash reports.
- Emit structured diagnostics without credentials, tokens, private keys, or unnecessary PII.
- Test normal, invalid, boundary, denied, interrupted, and recovery paths.

Rust does not replace threat modeling, authorization, dependency review, or secure IPC design.

### Desktop and UI
KDE Plasma and Qt remain the desktop foundation. Use C++ where required by upstream KDE/Qt and native integrations. Use QML for declarative interfaces and JavaScript only for limited UI behavior. The UI requests operations from narrow system services; services independently authenticate, authorize, validate, and enforce policy.

### Build and maintenance tooling
Bash and Python are permitted for controlled tooling. Scripts must be deterministic where practical, explicit about side effects, and safe under partial failure. They must never infer physical disks or silently format, erase, repartition, or change firmware. Build inputs and dependencies must be pinned or reproducibly identified and reviewed.

## 3. Application compatibility is separate

The OS implementation language policy does not restrict application languages. Support applications through established packaging where practical, including RPM and Flatpak. Potential ecosystems include native C/C++/Rust, Qt/QML, web (HTML/CSS/JavaScript/TypeScript), and Python. C#/.NET and Android compatibility require feasibility and security evaluation. Wine/Proton may support selected Windows applications; universal compatibility is not promised. Runtime support does not guarantee every application works or is secure.

## 4. Security and quality rules

1. Safe Rust by default; unsafe Rust remains forbidden in the initial workspace. Any exception needs a separate ADR, narrow scope, documented safety invariants, tests, and review.
2. Do not rewrite mature upstream components solely to increase Rust usage.
3. Treat all IPC, FFI, plugin, file, network, and process inputs as untrusted.
4. Define ownership, lifetime, error, and validation contracts for cross-language interfaces; keep unsafe wrappers small and auditable.
5. UI and scripting runtimes do not become privileged authorities.
6. Never embed secrets; sensitive data uses an approved OS security mechanism and is not logged.
7. Errors are explicit and safely propagated. No silent fallback that weakens security or changes a destructive operation's target.
8. Review dependency provenance, maintenance, licenses, vulnerabilities, and update paths.
9. Test malformed and boundary inputs; use fuzzing/property-based testing where warranted.
10. Security-sensitive changes require threat-model impact review and a second review before release.

## 5. Alternatives

| Option | Advantages | Disadvantages | Outcome |
|---|---|---|---|
| Rust-only OS | Memory-safety potential for new and rewritten code | Conflicts with kernel, drivers, KDE/Qt, upstream ecosystem; costly rewrites and compatibility risk | Rejected |
| C/C++-first | Direct alignment with much of Linux/KDE and mature APIs | Makes C/C++ the default for new owned services despite Rust's suitability for many | Rejected as default |
| Rust-first with upstream interoperability | Rust where valuable; retain mature platform and ecosystem | Multiple toolchains and disciplined interface boundaries required | **Accepted** |

## 6. Consequences

**Benefits:** Rust preference for new owned services; retained Linux hardware and KDE/Qt ecosystem; explicit separation of UI and privileged authority; practical non-privileged build tooling.

**Costs and residual risks:** multiple languages increase maintenance complexity; C/C++ and FFI remain attack surfaces; kernel Rust maturity varies by subsystem; runtime support does not guarantee application compatibility; language choice alone does not make the OS secure.

## 7. Implementation checklist

- [ ] Apply the strategy to new subsystem proposals.
- [ ] Keep workspace unsafe Rust forbidden unless a future ADR changes the rule.
- [ ] Document IPC/FFI contracts before implementation.
- [ ] Add language-appropriate formatting, lint, test, and static-analysis checks.
- [ ] Review dependency provenance and licenses before adding dependencies.
- [ ] Record exceptions in ADRs.
- [ ] Revisit when desktop, kernel, or service architecture materially changes.

## 8. Glossary

- **FFI:** Foreign Function Interface; calls across programming languages.
- **IPC:** Inter-process communication.
- **Privileged service:** A process with authority beyond the ordinary user session.
- **Upstream component:** Software maintained by its original project, such as Linux or KDE.
- **Trusted computing base:** Components whose correctness and security are relied upon to protect the system.
