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

The script refuses non-root execution, non-Debian/Trixie systems, non-amd64 guests, missing required tools, a dirty Git checkout, output paths outside its dedicated `/var/tmp/scorpionos-live-build*` namespace, symbolic-link build directories, non-root-owned build directories, and non-empty build directories. It requires a clean checkout so the recorded commit identifies the exact source state. When the checkout is owned by a non-root user, it runs Git metadata inspection as that owner via `runuser`; it does not weaken Git's dubious-ownership protection or mark the repository safe for root. The default output directory is `/var/tmp/scorpionos-live-build`. To run a separate build, set `SCORPIONOS_BUILD_DIR` to a new named sibling such as `/var/tmp/scorpionos-live-build-second`. The script does not automatically clean or delete an existing build directory.

The script runs `lb config` once in a fresh build directory with explicit Debian 13, amd64, live-system, ISO-hybrid, `main`-only, no installer, no firmware, no recommended packages, and no system-wide live-build defaults. The script explicitly sets `--apt-secure true` so APT metadata signature verification remains enabled; do not add unauthenticated or third-party sources. It then runs `lb build` under a bounded timeout (four hours by default; configurable with `SCORPIONOS_BUILD_TIMEOUT_SECONDS`, with a hard maximum of 86,400 seconds). The package list is maintained in `config/package-lists/scorpionos-base.list.chroot`.

`lb build` downloads packages from the guest's configured Debian repositories and writes generated files only inside the dedicated guest build directory. Review the effective APT source configuration before running it and ensure it contains only trusted official Debian Trixie sources with the `main` component and no embedded credentials. The script records the source commit, build start/completion timestamps, Debian release, architecture, live-build package version, and timeout in `build-metadata.txt`. Command output is retained in `build.log`. Both files, the package manifest, and the installed package/version/status inventory are restricted to root access by the build directory/file permissions.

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

## Immutable Debian archive inputs — design gate

The current script still resolves packages from moving Trixie repositories. Recording the resolved package versions after a build is useful provenance, but it does not freeze the inputs used by that build.

The next implementation must use explicit, immutable Debian snapshot identifiers for every archive that contributes packages. At minimum, this means separately identifying the Debian archive used for bootstrap/chroot packages and the Debian security archive used for security updates. The implementation must also inspect the effective APT sources generated by live-build and account for the Trixie updates suite; it must not assume that pinning only one mirror freezes every package source.

Design constraints:

- Use the official `snapshot.debian.org` archive over HTTPS and a fixed UTC snapshot identifier in the documented `YYYYMMDDTHHMMSSZ` format. The Debian snapshot service documents timestamped archive URLs and APT use at [snapshot.debian.org](https://snapshot.debian.org/).
- Treat the Debian archive and Debian security archive as separate inputs. Select timestamps that actually exist for each archive; do not invent a timestamp or silently fall back to a moving mirror.
- Pin the build-time mirrors used by live-build for bootstrap and chroot package retrieval. The Debian Live manual documents that bootstrap/chroot and binary/runtime mirrors serve different purposes; inspect the resulting configuration and APT source files to confirm every build-time source is pinned. See [live-build mirror configuration](https://live-team.pages.debian.net/live-manual/html/live-manual/customizing-package-installation.en.html).
- Keep APT signature verification enabled (`--apt-secure true`). Never use `trusted=yes`, `allow-insecure`, `--no-check-certificate`, or an unauthenticated repository. Snapshot age may require special handling of APT's `Valid-Until` freshness check; if needed, scope that exception only to the exact immutable snapshot sources, document why it is required, and retain Release/InRelease signature verification. Do not globally disable APT freshness checks.
- Record both requested snapshot identifiers, the effective repository URLs and suites, the SHA-256 of each retrieved `InRelease` (or `Release` plus detached signature), the Debian archive keyring package/version, and the package manifest/version inventory in the build metadata.
- Fail closed if a snapshot identifier is missing or malformed, a required snapshot is unavailable, an unexpected repository/component is present, or signature verification fails. Do not fall back to `deb.debian.org`, `security.debian.org`, or any third-party source during a pinned build.
- Keep the final live image's runtime package sources as a separate design choice. Build-time snapshot pinning must not accidentally leave an obsolete snapshot configured for end users.

**Implementation status:** design only. No snapshot timestamp has been selected, no live-build mirror override has been implemented, and no build has yet been executed against a pinned snapshot. The current build script therefore remains non-reproducible with respect to repository state. A timestamp must be selected only after confirming archive availability and the effective live-build source configuration; then the script, tests, metadata, and build procedure can be updated together.

APT's `Snapshot` source option is also documented by the [Debian APT sources.list manual](https://manpages.debian.org/trixie/apt/sources.list.5.en.html). Do not mix the APT snapshot-selection mechanism with live-build mirror overrides unless the effective sources are verified end to end.

