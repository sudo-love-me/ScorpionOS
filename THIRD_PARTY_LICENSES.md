# Third-party license inventory

**Status:** Initial inventory; update before adding or redistributing dependencies.

ScorpionOS is built on upstream projects and packages. Each component keeps
its own license. Do not assume this repository's Apache-2.0 license applies
to upstream code, firmware, fonts, icons, wallpapers, or other assets.

| Component / source | Role | License handling |
| --- | --- | --- |
| Linux kernel | Operating-system kernel | Preserve upstream GPL-2.0-only licensing and notices, as applicable |
| Fedora packages | Base distribution | Preserve each package's upstream license and notices |
| KDE Plasma | Desktop environment | Preserve per-project and per-component licenses |
| Rust toolchain | Build tools and language runtime | Preserve upstream licenses |
| Rust crates added later | ScorpionOS libraries | Review each crate's license and transitive dependencies before adoption |

## Required review for every new dependency

- Record exact crate/package name and version.
- Record direct and transitive license information.
- Check project maintenance, source provenance, and security advisories.
- Review build scripts and procedural macros before executing them.
- Preserve required notices and source-offer obligations.
- Do not vendor or redistribute binaries until their licensing is verified.

This file is not legal advice and is not a complete bill of materials.
