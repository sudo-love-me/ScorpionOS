# Debian Live Image Prototype — Build and Verification

- Document ID: BUILD-IMG-001
- Status: Draft / implementation proposal
- Target: Debian 13 (Trixie), amd64
- Related: ADR 0006, REQ-IMG-001, TEST-IMG-BUILD-001, RISK-IMG-001, DEVICE_TEST_READINESS.md

## Objective

Produce the smallest practical ScorpionOS live ISO to validate the Debian `live-build` pipeline and UEFI boot path. This is a build-system prototype, not a usable privacy operating system and not a security release.

## Deliberate exclusions

The first prototype contains no desktop environment, Tor customization, persistence, cybersecurity toolkit, installer, non-free firmware, or third-party repositories. The build explicitly uses Debian's `main` archive, disables installer and firmware inclusion, and ignores system-wide live-build defaults. It is not intended for sensitive activity. It does not yet implement ScorpionOS amnesia, network isolation, traffic policy, or hardened user-session controls.

## Build isolation

The build must run inside a disposable Debian 13 amd64 virtual machine. Do not run the image build directly on the Windows host or against a physical disk. Do not attach host block devices, pass through USB storage, or expose writable host folders to the build VM. Keep the VM network limited to the access required for Debian package retrieval; do not add third-party repositories.

For the current 16 GiB-RAM ThinkPad with 111 GB free on its 237 GB internal volume, use a conservative planning target of 4 vCPUs, 6 GiB RAM, and a dynamically allocated 48 GiB virtual disk. A dynamic disk does not consume its full maximum immediately, but can grow toward that limit. If it reached 48 GiB, approximately 63 GB of the currently free host space would remain before accounting for other host changes. Keep at least 30 GB free on the Windows volume; stop and reassess if free space approaches that reserve. Confirm virtualization support and the exact VM storage location before creating it. The VM disk must be a new file in an explicitly selected location and must not overlap a physical disk or partition. These are planning values, not an instruction to create or resize a disk.

## Build prerequisites

- Debian 13 (Trixie) amd64 guest.
- `live-build`, `ca-certificates`, `git`, `bash`, `coreutils` (including `timeout` and `stat`), `findutils`, `util-linux` (for `runuser` when the checkout is not root-owned), and `dpkg` installed from Debian's `main` archive.
- Network access to configured Debian package mirrors.
- 6 GiB guest RAM for the planned allocation and sufficient free virtual-disk capacity for package caches and generated artifacts.
- A clean checkout of the ScorpionOS prototype branch.

## Build procedure

Run inside the disposable guest, from the repository checkout:

```bash
sudo apt-get update
sudo apt-get install --no-install-recommends live-build ca-certificates git
```

Before building, inspect the guest's APT sources and verify that they point only to official Debian Trixie repositories and the `main` component. Do not proceed if a third-party or non-free component is configured.

Then run:

```bash
sudo bash scripts/build-live-image.sh
```

The script refuses non-root execution, non-Debian/Trixie systems, non-amd64 guests, missing required tools, a source checkout that is not entirely root-owned, any group/world-writable source-tree entry, a dirty Git checkout, output paths outside its dedicated `/var/tmp/scorpionos-live-build*` namespace, symbolic-link build directories, non-root-owned build directories, and non-empty build directories. This root-owned checkout requirement is a deliberate privilege-boundary control: the script sources repository helper files and runs live-build as root, so a non-root owner must not be able to replace those files after validation. Create a fresh root-owned clone of the exact reviewed commit inside the disposable VM (do not reuse a user-owned working checkout), for example:
```bash
sudo git clone https://github.com/sudo-love-me/ScorpionOS.git /opt/scorpionos-build
sudo git -C /opt/scorpionos-build checkout <reviewed-commit-sha>
sudo git -C /opt/scorpionos-build status --porcelain --untracked-files=all
```
The status command must return no output. Keep the checkout and its parent directory inaccessible for unprivileged modification. The script checks ownership and group/world write permissions across the checkout before sourcing any repository-controlled helper. The default output directory is `/var/tmp/scorpionos-live-build`. To run a separate build, set `SCORPIONOS_BUILD_DIR` to a new named sibling such as `/var/tmp/scorpionos-live-build-second`. The script does not automatically clean or delete an existing build directory.

The script runs `lb config` once in a fresh build directory with explicit Debian 13, amd64, live-system, ISO-hybrid, `main`-only, no installer, no firmware, no recommended packages, and no system-wide live-build defaults. The script explicitly sets `--apt-secure true` so APT metadata signature verification remains enabled; do not add unauthenticated or third-party sources. It then runs `lb build` under a bounded timeout (four hours by default; configurable with `SCORPIONOS_BUILD_TIMEOUT_SECONDS`, with a hard maximum of 86,400 seconds). The package list is maintained in `config/package-lists/scorpionos-base.list.chroot`.

`lb build` downloads packages from the guest's configured Debian repositories and writes generated files only inside the dedicated guest build directory. Review the effective APT source configuration before running it and ensure it contains only trusted official Debian Trixie sources with the `main` component and no embedded credentials. The script records the source commit, build start/completion timestamps, Debian release, architecture, live-build package version, and timeout in `build-metadata.txt`. Before copying the configuration into the root-owned build directory, it enforces a strict allowlist: the configuration may contain only `package-lists/*.list.chroot` inputs. Custom `config/archives`, `auto` scripts, hooks, stage overrides, binary package lists, symbolic links, special files, and group/world-writable files or directories are rejected before `lb config` runs. It records SHA-256 hashes for every regular configuration file in `build-config-sha256.txt`, then verifies that the copied configuration tree is still safe and byte-for-byte matches that manifest before invoking `lb config`. A mismatch or unsafe copied path aborts the build. Automated regression tests cover symbolic links, special files, writable files and directories, forbidden archive/auto directories, unchanged copies, and post-copy tampering. This protects the privileged build from consuming a configuration copy that differs from the validated source at the copy boundary; it does not eliminate all possible concurrent mutation races or prove the build reproducible. Command output is retained in `build.log`. The metadata, configuration manifest, package manifest, and installed package/version/status inventory are restricted to root access by the build directory/file permissions.

The build-configuration validator checks each `find` operation's exit status separately from its result. A filesystem traversal error therefore aborts validation instead of being interpreted as an empty, safe configuration tree. Regression tests inject a failed `find` command and verify both tree and layout validation fail closed. Manifest generation and verification also enable pipeline failure propagation inside a subshell, so errors from `find`, `sort`, or `sha256sum` cannot be hidden by a successful later pipeline stage. A new manifest is generated in a temporary file and published by an atomic hard-link operation only after successful non-empty generation; an existing destination is never overwritten. Verification hashes into a temporary file and compares only after successful generation, then removes the temporary file on success or failure. Regression tests inject a failed `find` in both manifest operations and confirm that no partial manifest is published and no verification temporary file remains. Additional cases inject `sort` and `xargs` failures, verify an existing manifest is never overwritten, and reject a tampered manifest while cleaning verification temporary files.

The APT source audit also treats filesystem traversal errors as audit failures rather than interpreting an empty result as a clean directory. Regression tests cover a symlink, directory, and FIFO at the top-level `sources.list` path, plus a FIFO directly inside `sources.list.d`. The audit remains a post-build detection control: it does not prevent an unexpected source from being used earlier during package retrieval.

## Artifact checks

1. Record the exact Git commit, Debian guest image/version, `live-build` version, package source configuration, command output, exit code, and build date/time.
2. Confirm the non-empty generated package manifest at `binary/live/filesystem.packages` (copied to `package-manifest.txt`) and the installed package/version/status inventory in `package-versions.tsv`. Record the generated ISO filename, byte size, and SHA-256 checksum.
3. Inspect the generated package manifest and confirm only the intended package sources and package set were used.
4. Do not label the image reproducible based on one build. Perform a second clean build in a newly created disposable build directory/guest and compare artifact hashes and documented differences.
5. Retain build logs and manifests as evidence, excluding credentials and personal data.

**Reproducibility limitation:** `package-versions.tsv` records the exact package versions resolved in one build, but the current `trixie` APT suite is not pinned to an immutable repository snapshot. Recording resolved versions is provenance, not input pinning. Do not claim reproducibility until the Debian repository state and other build inputs are fixed or otherwise immutably identified and a second build has been compared.

## UEFI boot test in QEMU

Run the boot test in a disposable test VM or on a host where QEMU and OVMF are installed. The ISO is read-only input; do not expose physical disks or USB devices to QEMU. Use a fresh copy of the OVMF variable store for each test. Resolve the actual OVMF firmware paths from the installed package rather than assuming a path.

Example command after setting the three paths to verified local files:

```bash
cp -- "$OVMF_VARS_TEMPLATE" "$TEST_DIR/OVMF_VARS.fd"
qemu-system-x86_64 \
  -machine q35,accel=tcg \
  -m 4096 \
  -smp 2 \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$TEST_DIR/OVMF_VARS.fd" \
  -cdrom "$ISO_PATH" \
  -boot order=d \
  -nic none
```

TCG is software emulation and may be slow. A successful boot requires observable evidence that UEFI firmware starts the ISO, the live bootloader/kernel starts, and the live environment reaches its expected console/login state without a fatal error. Capture the QEMU command, QEMU/OVMF versions, console output or screenshots, exit/stop reason, and ISO checksum. A QEMU boot does not establish physical hardware compatibility.

## Failure handling

- Stop on unexpected output, timeout, checksum mismatch, missing package provenance, or any attempt to access host block devices or USB storage.
- Do not automatically retry a failed build or boot test until the cause is understood.
- Preserve the failing logs and exact command; do not erase the failed build directory until evidence has been reviewed.
- Do not use `lb clean --purge` as an automatic recovery step. Cleanup must be scoped to the dedicated disposable build directory and performed only after evidence capture.

## Acceptance criteria

- The image is built from the documented Debian 13 amd64 configuration and `main` archive only.
- Build completes with a recorded exit status, package manifest, tool versions, and SHA-256 checksum.
- A second build comparison is recorded; reproducibility claims are limited to observed results.
- The ISO boots under QEMU with OVMF/UEFI and reaches the expected live console state.
- No host block device, physical USB device, firmware setting, or internal laptop disk is modified.
- The test report and traceability registers are updated with actual results. No test is marked passed without evidence.

## Current verification status

The current guarded script has not yet been run to produce an evidence-linked artifact. A prior ISO exists at `/var/tmp/scorpionos-live-build-retry1/live-image-amd64.hybrid.iso`, from local checkout commit `e78007e84637c28d2f6fe3dc5aa61d7cab96c62d` (339,738,624 bytes; SHA-256 `c5aafaecd2b6cd749b04d78ea83f2f3a9f8aefb339fef8f47460e8b585bf6653`). `file` identified an ISO 9660 image and `xorriso` found BIOS and UEFI El Torito entries, but QEMU/OVMF attempts stalled at graphical-mode screens and did not demonstrate a successful live boot. That earlier artifact does not verify the current guarded script, its package-version inventory, or its provenance. A second build comparison and a conclusive QEMU/OVMF test remain outstanding.

## Immutable Debian archive inputs — implemented controls

The build script now requires two explicit immutable snapshot inputs and fails before starting the build if either is missing or malformed:

- `SCORPIONOS_DEBIAN_SNAPSHOT`: timestamp for `https://snapshot.debian.org/archive/debian/`.
- `SCORPIONOS_SECURITY_SNAPSHOT`: timestamp for `https://snapshot.debian.org/archive/debian-security/`.

Both values must use the exact UTC format `YYYYMMDDTHHMMSSZ`, represent a valid calendar time, and be earlier than the current UTC time. There is deliberately no default timestamp: an operator must choose and verify the archive state intended for a particular build. The official snapshot service documents timestamped APT repository URLs and its timestamp lookup behavior at [snapshot.debian.org](https://snapshot.debian.org/).

Example invocation (replace the placeholders with verified timestamps from the relevant archive pages):

```bash
sudo env \
  SCORPIONOS_DEBIAN_SNAPSHOT='YYYYMMDDTHHMMSSZ' \
  SCORPIONOS_SECURITY_SNAPSHOT='YYYYMMDDTHHMMSSZ' \
  bash scripts/build-live-image.sh
```

The script configures live-build's bootstrap and chroot mirrors to the Debian snapshot and its chroot security mirror to the separate Debian Security snapshot. The Debian Live manual confirms that bootstrap/chroot mirrors control build-time retrieval while binary mirrors control repositories placed in the resulting image; the script explicitly keeps runtime mirrors on the official current Debian endpoints. The manual also documents that `config/archives/*.list.chroot` and `.list.binary` files add repositories automatically, so the effective-source audit is necessary in addition to explicit mirror options. See [live-build mirror configuration](https://live-team.pages.debian.net/live-manual/html/live-manual/customizing-package-installation.en.html).

APT's `Valid-Until` freshness check is disabled for the live-build APT invocations using the documented build-time `--apt-options` mechanism, because historical snapshots may contain expired freshness metadata. This does **not** disable repository signature verification: `--apt-secure true` remains explicit, and the script does not use `trusted=yes`, insecure-repository flags, or certificate bypasses. This exception is limited to the disposable build operation; it is not copied into the runtime image. The Debian Live manual documents this snapshot-specific example and warns against treating it as suitable for a final runtime image: [APT build-time configuration](https://live-team.pages.debian.net/live-manual/html/live-manual/customizing-package-installation.en.html).

After `lb build` completes, the script audits the retained chroot APT source configuration in both legacy `.list` and Deb822 `.sources` formats. It fails unless exactly two active sources exist: the requested Debian `trixie` `main` snapshot and the requested Debian Security `trixie-security` `main` snapshot. Unexpected mirrors, suites, components, source types, extra entries, and symbolic-link source files cause a hard failure. This audit is post-build: it rejects an artifact whose retained source configuration is unexpected, but it does not prevent packages from having already been fetched during that build. Automated tests exercise valid legacy and Deb822 inputs and reject unexpected repositories, extra components, and symbolic links. After the audit, the script requires non-empty cached `InRelease` metadata for both requested snapshot URLs and writes SHA-256 hashes to `release-metadata-sha256.txt`. The requested timestamps and exact URLs are also recorded in `build-metadata.txt`. Existing package manifest and installed package/version inventory recording remains in place. Missing or unexpected snapshot metadata causes a hard failure; there is no fallback to moving Debian mirrors for build-time package retrieval.

**Verification status:** the input validator has automated positive and negative test cases and is run by the documentation CI workflow. The live-build mirror selection, actual snapshot availability, APT signature verification, retained `InRelease` metadata, and package resolution have not yet been exercised in the disposable Debian build VM. The snapshot timestamps must be selected and checked before that build. No reproducibility or successful-image-build claim is made until the build and second-build comparison are completed.

APT's `Snapshot` source option is separately documented in the [Debian APT sources.list manual](https://manpages.debian.org/trixie/apt/sources.list.5.en.html); this implementation uses live-build's explicit mirror options rather than relying on that APT source-selection feature.


## APT source audit hardening

The retained-source audit now rejects per-source option blocks in legacy `.list` entries and rejects unrecognized Deb822 fields. This is intentional: source-level options and fields can alter trust, signature, freshness, architecture, or package-selection behavior. The prototype accepts only the exact source identity fields required to identify the two snapshot repositories, plus an optional single `Enabled: yes` field. Disabled sources, duplicate fields, malformed enabled values, and unknown fields fail closed. Regression tests cover `trusted=yes`, unknown Deb822 trust fields, invalid `Enabled` values, and duplicate `Enabled` fields.

This remains a post-build configuration audit. It does not prevent an unsafe source from being used before the audit executes, and it does not replace verification of the APT configuration and signed metadata during the disposable-VM build. The audit is restricted to the locations APT reads: the top-level `sources.list` file and direct regular-file entries in `sources.list.d`. A symlinked or non-regular `sources.list`, a symlinked or non-directory `sources.list.d`, nested directories, special entries, and unrecognized files in `sources.list.d` are rejected. This restriction is intentionally stricter than APT's behavior for ignored files so the prototype has one unambiguous source layout.


The APT source audit also checks the exit status of the final NUL-delimited source-file enumeration. It does not use process substitution for this security-sensitive discovery step because Bash process substitution does not propagate the producer command's exit status to the consuming loop. The audit now captures the result in a private temporary file, checks `find` directly, and removes the temporary file before parsing. A regression test injects failure specifically into this final enumeration and requires the audit to reject the source tree. This closes a traversal-error path that could otherwise have been mistaken for an empty source-file list.


The APT enumeration regression coverage also verifies that temporary-file creation failure aborts the audit and that a temporary file created before an injected `find` failure is removed. These tests protect both fail-closed behavior and cleanup of the security-sensitive discovery path.


The APT source audit regression suite also instruments a successful enumeration and verifies that its private temporary file is removed before the audit returns success. This complements the existing failure-path cleanup test and covers both normal and error exits from the discovery step.
