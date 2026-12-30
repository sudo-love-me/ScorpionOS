# Documentation Alignment Plan: Approved Language Strategy

- **Document ID:** DOC-ALIGN-LANG-001
- **Status:** Approved direction; updates pending review
- **Date:** 2026-12-30
- **Decision authority:** Project owner
- **Governing decision:** [ADR 0003 — Rust-first, Linux-compatible, C/C++-interoperable language strategy](../decisions/0003-language-strategy.md)

## 1. Purpose

This plan defines how existing ScorpionOS documentation must be updated so that architecture, engineering rules, roadmaps, security guidance, and contributor instructions consistently reflect the approved language strategy.

This is a documentation migration plan. It does not claim that the listed documents have already been revised or that the corresponding technologies are implemented.

## 2. Authoritative language direction

The canonical policy is:

> **Rust-first, Linux-compatible, C/C++-interoperable.**

- Rust is the preferred language for new ScorpionOS-owned system services and utilities when it provides a meaningful safety or maintenance benefit.
- C remains appropriate for the Linux kernel, drivers, firmware interfaces, and mature low-level upstream components.
- C++ remains appropriate for KDE Plasma, Qt, and mature components already built on that ecosystem.
- QML is the declarative UI language for Qt/KDE-based shell and settings interfaces.
- JavaScript is limited to supported UI behavior and integrations; it is not a privileged security authority.
- x86-64 Assembly is limited to small architecture-specific code where necessary.
- Bash is for controlled build, orchestration, and recovery scripts with strict validation and fail-safe behavior.
- Python is for development tooling, tests, image-build helpers, and non-privileged automation.
- Application language/runtime compatibility is a separate matter from the languages used to implement the operating system.

All wording in other documents must defer to ADR 0003. If a conflict exists, ADR 0003 is authoritative until a later accepted ADR supersedes it.

## 3. Required documentation changes

| Priority | Existing document | Required update |
|---|---|---|
| P0 | `README.md` | Replace the vague Rust-only impression with the approved strategy; add a concise language-role summary and link to ADR 0003. Clearly distinguish implementation languages from application compatibility. |
| P0 | `docs/architecture/system-overview.md` | Add the language-layer architecture: Rust-owned services/utilities; upstream C kernel/drivers; C++/Qt/KDE; QML/JavaScript UI; scripts/tooling. Document trust boundaries and FFI review requirements. |
| P0 | `docs/decisions/0002-rust-scope.md` | Mark as superseded or clarified by ADR 0003 after confirming the historical decision remains represented. Add a link to ADR 0003; do not silently rewrite the historical record. |
| P0 | `docs/governance/ENGINEERING_BASELINE.md` | Add language policy as an authoritative engineering control. State that Rust-first is not Rust-only, and list required review controls for C/C++, FFI, UI, scripts, and dependencies. |
| P0 | `CONTRIBUTING.md` | Add language selection rules, formatting/static-analysis expectations by language, FFI review requirements, and guidance against unnecessary upstream rewrites. |
| P1 | `docs/architecture/boot-flow.md` | Clarify that the boot chain uses established upstream components; do not imply a custom Rust bootloader. Identify any future ScorpionOS-owned boot utilities as subject to ADR 0003. |
| P1 | `docs/roadmap/MASTER_ROADMAP.md` | Replace broad Rust-only-sounding wording with the approved policy; add language governance as a cross-cutting workstream and link to ADR 0003. |
| P1 | `docs/roadmap/phases/01-development-foundation.md` | Define Rust as the initial enforced toolchain; add language-specific tooling only when C/C++, QML, Bash, or Python source is actually introduced. |
| P1 | `docs/roadmap/phases/02-base-distribution-image-pipeline.md` | State that image tooling may use upstream languages; keep build tooling distinct from privileged runtime components. |
| P1 | `docs/roadmap/phases/03-boot-kernel-hardware.md` | State that upstream kernel/drivers remain C-based where applicable; Assembly is exceptional and minimal; Rust kernel work is not a production dependency. |
| P1 | `docs/roadmap/phases/05-core-services-device-management.md` | Make Rust the preferred language for new ScorpionOS-owned services where appropriate; define narrow IPC and privilege boundaries. |
| P1 | `docs/roadmap/phases/08-desktop-environment-ux.md` | Identify KDE/Qt C++ and QML as the desktop integration baseline; keep JavaScript/UI code outside privileged authorization. |
| P1 | `docs/roadmap/phases/09-applications-packaging-compatibility.md` | Separate OS implementation languages from supported app runtimes; define compatibility as tested application/runtime/package combinations. |
| P2 | `docs/roadmap/phases/04-storage-filesystems-recovery.md`, `06-networking-connectivity.md`, `07-security-hardening.md`, `10-installer-live-environment.md`, `11-local-ai.md`, `12-amnesiac-usb-mode.md`, `13-quality-accessibility-localization.md`, `14-release-engineering-lifecycle.md`, `15-hardware-expansion-ecosystem.md`, `16-advanced-research.md` | Add language guidance only where the phase actually introduces code or tooling. Do not copy the full language table into every phase. Reference ADR 0003 and preserve the phase's technical scope. |
| P2 | `SECURITY.md`, `security/THREAT_MODEL.md` | Add mixed-language and FFI risks to the security review scope where relevant. Do not suggest that choosing Rust alone makes a component secure. |
| P2 | `docs/requirements/requirements.csv` | Add traceable requirements for language governance, FFI safety, privileged-service boundaries, and application compatibility separation. |
| P2 | `docs/verification/TEST_REGISTER.csv` | Add verification cases for FFI boundaries, input validation, UI-to-service authorization, script safety, and language-specific static analysis as components are introduced. |

## 4. Recommended update order

1. **Establish the source of truth:** add and review ADR 0003.
2. **Update core architecture:** system overview and boot flow.
3. **Update governance:** engineering baseline, contributor instructions, and security threat model.
4. **Update product-facing documentation:** README and master roadmap.
5. **Update phase plans:** phases 01–16, prioritizing phases that introduce code.
6. **Update traceability:** requirements and test register.
7. **Run consistency review:** search for contradictory phrases such as “Rust-only,” “all system code in Rust,” or claims that QML/JavaScript controls privileged operations.
8. **Review the complete diff:** ensure no implementation status or compatibility claim has been invented.
9. **Run documentation checks and relevant CI.**
10. **Request owner review before merge.**

## 5. Documentation rules

- Link to ADR 0003 rather than duplicating the full policy in every file.
- Preserve historical decision records. Mark them superseded only when the newer ADR genuinely replaces their decision.
- Do not change a document's implementation status merely because the language policy is approved.
- Do not add a toolchain, dependency, compiler, or CI job before a project component requires it.
- Do not promise universal support for a language or application ecosystem.
- Distinguish upstream components from ScorpionOS-maintained components.
- Distinguish development/build tooling from software shipped in the privileged runtime.
- Document FFI ownership, lifetime, error, panic/exception, and trust assumptions whenever Rust crosses a C/C++ boundary.
- All changes must remain reviewable, testable, and traceable to ADR 0003.

## 6. Acceptance criteria

This documentation migration is complete when:

- Every P0 document is updated and links to ADR 0003.
- Every P1 document has been reviewed and either updated or explicitly marked as not requiring a language-specific change.
- P2 documents have been reviewed without unnecessary boilerplate duplication.
- No active document contradicts the accepted language strategy.
- Requirements and verification records cover the new cross-language security obligations where applicable.
- The repository's CI and documentation checks pass.
- The pull request contains a change summary and evidence; it is not merged without owner approval.

## 7. Out of scope

This plan does not authorize:
- Rewriting the Linux kernel, drivers, KDE, or Qt in Rust.
- Introducing all listed languages or toolchains immediately.
- Enabling unsafe Rust.
- Granting UI, scripts, or AI direct privileged authority.
- Changing the base distribution, boot chain, installer, storage layout, or disk operations.
- Claiming compatibility for untested applications.

## 8. Tracking

Track each document update in the pull request checklist. Record any deferred update with its reason and the phase in which it will be addressed. Any substantive change to the approved language roles requires a new or amended ADR and owner review.
