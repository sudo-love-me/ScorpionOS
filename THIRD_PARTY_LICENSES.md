# Third-party license inventory

**Status:** Initial inventory; update before adding or redistributing dependencies.

ScorpionOS proposes Debian 13 (Trixie) as its initial live-only platform.
Each upstream project and package retains its own license. Do not assume this
repository's Apache-2.0 license applies to upstream code, firmware, fonts,
icons, wallpapers, or other assets.

| Component / source | Role | License handling |
| --- | --- | --- |
| Debian 13 packages | Base live distribution | Preserve each package's upstream license and notices; inventory exact package versions in build outputs |
| Linux kernel | Operating-system kernel | Preserve upstream GPL-2.0-only licensing and notices, as applicable |
| systemd | Service manager | Preserve upstream license and notices |
| AppArmor | Mandatory access-control framework | Preserve upstream license and notices; verify package and profile provenance |
| APT / dpkg | Package and repository management | Preserve upstream licenses and notices |
| Rust toolchain | Build tools and language runtime | Preserve upstream licenses |
| Rust crates added later | ScorpionOS libraries | Review each crate's license and transitive dependencies before adoption |
| Optional desktop and application packages | User interface and applications | No desktop or application stack is selected here; review each component before inclusion |

## Required review for every new dependency

- Record exact package/crate name, version, source repository, and provenance.
- Record direct and transitive license information.
- Check project maintenance and security advisories.
- Review build scripts and procedural macros before executing them.
- Preserve required notices and source-offer obligations.
- Do not vendor or redistribute binaries until their licensing is verified.
- Generate and review an SBOM for release candidates.

This file is not legal advice and is not a complete bill of materials.
