# ADR 0004: Select an image builder for the first ScorpionOS prototype

- **Status:** Proposed — owner review required
- **Date:** 2026-12-30
- **Decision scope:** Development and disposable VM images only
- **Does not authorize:** USB writing, physical-disk installation, or release publishing

## Context

ScorpionOS needs a repeatable way to compose a Fedora-based system image from declared package and configuration inputs. The first useful artifact should be a disposable UEFI virtual-machine image. A live USB, installer, recovery image, and release pipeline require separate acceptance tests and must not be assumed to work merely because a VM image builds.

The build tool must support Fedora, be maintainable by a small project, make package inputs reviewable, provide a clear path to UEFI/QEMU testing, and permit package provenance, checksums, and build logs to be recorded.

## Candidates evaluated

| Candidate | Strengths | Trade-offs for ScorpionOS |
|---|---|---|
| **mkosi** | Fedora package is available; configuration-driven image composition; supports disk images and multiple output types; integrates with QEMU boot/testing workflows. | Requires careful control of repositories, package versions, host tooling, and privileged filesystem/image operations. Reproducibility must be demonstrated, not assumed. |
| **Fedora Image Builder / osbuild** | Fedora-supported image-building ecosystem; produces customized OS artifacts including VM images and OSTree commits; has a local image-builder executable. | More opinionated image types and workflows; some filesystem image operations require root. Need to verify desktop/live-media and installer requirements against supported image types. |
| **KIWI NG** | Declarative image descriptions; two-stage prepare/create model; supports bootable images for VMs, removable media, containers, and specialized targets. Fedora documents KIWI as a tool used for many Fedora variants. | Broader feature surface and description format to learn; Fedora's own variant descriptions and build conventions may add maintenance overhead for a small custom distribution. |

## Evidence reviewed

- Fedora's image-building guide describes KIWI as used for most Fedora variants, Image Builder for some variants, and mkosi as another capable option: https://fedoraproject.org/wiki/Building_a_Fedora
- Fedora's mkosi package description identifies it as a tool for bespoke images and lists disk-image, bootloader, VM, and container use cases: https://packages.fedoraproject.org/pkgs/mkosi/mkosi/
- The upstream mkosi project documents its supported configuration and invocation model: https://github.com/systemd/mkosi
- The osbuild Image Builder documentation describes local image building and supported distribution/artifact workflows: https://osbuild.org/docs/developer-guide/projects/image-builder/installation/
- KIWI NG documents a declarative, two-step workflow for bootable images: https://osinside.github.io/kiwi/

## Proposed decision

Evaluate **mkosi first for a disposable Fedora-based UEFI VM prototype**, subject to owner approval of this ADR. This is a limited prototype choice, not a final commitment to the production installer, live USB, or release pipeline.

Reasons:
1. Its configuration-driven model is a reasonable fit for a small team that needs to inspect package and image settings in source control.
2. Its disk-image and QEMU workflow aligns with the first acceptance target: boot in a disposable VM before any physical-device testing.
3. It avoids designing a custom image-building framework before we have evidence that an established tool is insufficient.

KIWI NG remains the strongest alternative if the required Fedora live-media, installer, or removable-media workflow proves better supported there. Fedora Image Builder remains a candidate if its supported artifact types meet the desktop and recovery-image requirements with less operational complexity.

## Required prototype evaluation

After owner approval, build only inside a disposable Linux build environment or isolated CI runner. The prototype must:

- Declare the Fedora release, repositories, package set, locale, services, kernel, boot components, and output format in reviewed configuration.
- Record exact tool versions, repository metadata, package NEVRAs, build logs, checksums, and a machine-readable build manifest.
- Avoid floating or unreviewed third-party repositories.
- Produce a VM disk artifact only; no physical disk target is permitted.
- Boot using UEFI firmware in QEMU/OVMF and pass documented smoke tests.
- Demonstrate clean rebuild behavior and describe which parts are and are not bit-for-bit reproducible.
- Preserve SELinux enforcing and avoid adding proprietary firmware/codecs without a separate owner decision.
- Keep secrets out of the image and build logs.

## Consequences and unresolved questions

- A successful build is not proof of secure boot, hardware support, installer safety, or reproducibility.
- Image-building tools may need elevated privileges for filesystem creation. Build isolation and artifact-path controls are mandatory.
- Fedora release selection and lifecycle remain a separate owner decision.
- The final choice may change after a documented prototype comparison.

## Approval record

**Owner decision:** Pending. No image-builder implementation or privileged image build is authorized by this proposed ADR.
