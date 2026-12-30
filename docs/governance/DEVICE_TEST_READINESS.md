# Device Testing Batch Readiness and First-Attempt Success Gate

**Status:** Mandatory project policy  
**Approved by:** Project owner, 2026-12-30  
**Applies to:** VM hardware emulation, physical hardware compatibility, removable media, firmware interaction, storage, networking, and device-specific validation

## 1. Policy

ScorpionOS will conduct device testing only as a planned batch. A batch is a predeclared group of related test cases executed against a clearly identified hardware/software configuration using one reviewed procedure and one evidence record. Do not run ad-hoc, isolated device experiments outside an approved batch.

A batch may contain multiple test cases on the project's single available laptop. A batch does not require multiple physical computers. Where additional identical devices become available, they may be grouped only when their hardware, firmware, boot mode, and test conditions are sufficiently equivalent.

**Readiness threshold:** Before a device-testing batch begins, the engineering lead must document an evidence-based estimate of at least **90% probability of completing the batch successfully on the first attempt**, without an unplanned retry, unsafe state, data loss, or unapproved device change.

The 90% value is a decision threshold, not a measured guarantee. Do not report it as a statistically validated probability unless there is a sufficiently large, representative historical dataset and a calibrated estimation method. In early ScorpionOS development, record it as an engineering confidence estimate and explain the evidence and uncertainty. If the estimate cannot be justified, the batch is **NO-GO**.

## 2. Batch definition

Each batch record must identify:

- Batch ID, owner, reviewer, date, scope, and intended outcome.
- Exact hardware model and known variants; CPU, RAM, GPU, storage model/capacity, network adapter, firmware/UEFI version, Secure Boot state, and relevant peripherals.
- Exact ScorpionOS image/build identifier, source commit, image hash, kernel, boot mode, and configuration.
- Test cases, sequence, expected results, pass/fail criteria, time budget, and evidence to collect.
- Prerequisites, environmental assumptions, known limitations, and dependencies.
- Whether tests are read-only, write-capable, destructive, network-active, or firmware-affecting.
- Recovery/rollback steps, recovery media availability, and explicit stop conditions.
- Estimated first-attempt success probability (must be at least 90%), rationale, evidence references, reviewer, and residual uncertainty.

Do not combine materially different hardware or firmware profiles into one confidence estimate. Split them into separate batches.

## 3. Evidence required for the 90% readiness estimate

The estimate must be supported by all applicable evidence below:

1. **Configuration match:** The tested or simulated configuration matches the target device and firmware closely enough to justify extrapolation.
2. **Build integrity:** Image and artifacts have verified hashes and provenance; the source commit is known.
3. **Preflight:** Required tools, drivers, power, storage capacity, cables, network, and test environment are confirmed.
4. **Prior validation:** Relevant test cases passed in a disposable VM or lower-risk environment; known failures are resolved.
5. **Procedure quality:** Steps are deterministic, independently reviewed, and include explicit expected outputs and error handling.
6. **Recovery readiness:** Recovery steps are documented and practicable; backups exist where user data could be affected.
7. **Risk containment:** The test cannot unexpectedly write to the internal SSD, change firmware, weaken security controls, or expose data.
8. **Observability:** Logs and evidence can identify the failure point without collecting secrets or unnecessary personal data.

If any safety-critical prerequisite is unknown, the batch is NO-GO regardless of the numerical estimate.

## 4. Go/no-go calculation and review

The reviewer records one estimate for the whole batch, not an average that hides a weak test. The estimate should be conservative and consider the least mature/highest-risk test case. Do not simply assign 90% to satisfy the gate.

Use this record format:

| Field | Required record |
|---|---|
| Estimated first-attempt success | Percentage value, e.g. 90% |
| Evidence basis | Prior identical/similar test results, configuration match, preflight, build integrity |
| Unknowns | Explicit list; no blank assumptions |
| Failure impact | Data loss, device unavailability, security/privacy regression, or no impact |
| Recovery | Tested or documented recovery path |
| Reviewer decision | GO / NO-GO |
| Rationale | Why the estimate is credible or why the batch is blocked |

A GO requires:
- Estimate at least 90%.
- All mandatory preflight checks passed.
- No unresolved critical safety uncertainty.
- Recovery and stop conditions reviewed.
- Required owner approval obtained for any operation listed in Section 6.

If any criterion fails, do not start. Reduce scope, run more non-destructive simulation, improve the procedure, or gather evidence, then reassess.

## 5. Batch execution and error handling

- Execute only the approved batch procedure and in its declared order.
- Check and record the result of every step. Never assume a command succeeded because it returned output.
- Validate exit status, expected files/devices, integrity hashes, and state changes.
- Use explicit timeouts and bounded retries for transient operations; never retry destructive writes automatically.
- On unexpected output, timeout, device identity mismatch, hash mismatch, partial write, or safety-policy violation: stop the batch immediately, preserve non-sensitive diagnostics, and do not continue to later steps.
- Do not run parallel operations against the same device or storage target.
- Never guess device paths, disk identifiers, partition names, or firmware settings.
- Confirm target identity immediately before any approved write. If identity is ambiguous, abort.
- Record actual results and deviations. A failed batch is not silently marked passed.
- After a failure, perform root-cause analysis and update the procedure and risk register before a new batch is approved.

## 6. Separate owner approval remains mandatory

Passing the 90% gate does **not** authorize a risky operation. Obtain explicit owner approval before:

- Writing, flashing, or overwriting a physical USB or disk.
- Formatting, repartitioning, erasing, or installing an operating system.
- Mounting or writing to the internal SSD.
- Changing UEFI/BIOS settings, Secure Boot keys, TPM state, or firmware.
- Enabling persistence or changing encryption/recovery configuration.
- Running tests that expose data to third-party systems or weaken Tor/firewall policy.

The approval request must state exact target, operation, expected effect, data-loss risk, alternatives, recovery plan, and reversibility.

## 7. Initial ScorpionOS application

The initial hardware target is the Lenovo ThinkPad T480s. Start with source review and disposable QEMU/OVMF testing. Do not infer physical hardware compatibility from VM success. Before physical testing, complete a read-only hardware inventory and verify the exact Wi-Fi adapter, firmware/UEFI configuration, storage layout, and relevant device variants.

Because the project currently has one laptop, a batch can be a controlled suite of multiple non-destructive checks against that single, fully identified configuration. This satisfies the batch requirement without pretending multiple physical devices are available.

No physical USB write, firmware change, or internal SSD modification is authorized by this policy.

## 8. Required records

Every batch must have:
- A batch plan and readiness estimate.
- Preflight checklist and reviewer sign-off.
- Step-by-step execution log with exit status and evidence.
- Failure/incident record for any unexpected result.
- Updated test register and risk register entries.
- Post-batch review stating pass/fail, deviations, and lessons learned.

A batch is complete only when evidence has been reviewed and all failures are resolved or explicitly dispositioned. A successful batch does not establish compatibility with untested devices.
