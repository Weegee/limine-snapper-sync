# limine-snapper-sync
Deutsch: [README.de.md](README.de.md)

Arch Linux package of [limine-snapper-sync](https://gitlab.com/Zesko/limine-snapper-sync) (Snapper snapshots as Limine boot entries), built from source, for x86_64.

## Installation

Requirement: the package repository p94, set up with the package `p94-client` ([p94-repo](https://github.com/Weegee/p94-repo)).

1. Install the package:

   ```fish
   sudo pacman -S p94/limine-snapper-sync
   ```

2. Check the installed package:

   ```fish
   pacman -Q limine-snapper-sync
   ```

   ```text
   limine-snapper-sync 1.33.3-1
   ```

`p94/` picks this package also when another repository has one of the same name. Setup and use: `/usr/share/doc/limine-snapper-sync/README.md` (from upstream).

## Build it yourself

You need `base-devel`, `git`, about 6 GB of free memory and about 500 MB of downloads:

```fish
make dist
mkdir -p ~/Temp/limine-snapper-sync-build
cp dist/limine-snapper-sync-*.tar packaging/arch/PKGBUILD ~/Temp/limine-snapper-sync-build
env -C ~/Temp/limine-snapper-sync-build makepkg -s
```

## What the build checks

- Upstream source: a pinned commit, named by a tag signed with the upstream author's key.
- GraalVM and Gradle: pinned SHA256 of the upstream release files.
- Java libraries and Gradle plugins: pinned SHA256 in `files/verification-metadata.xml`.

## Updates

A new upstream version needs a new release of this package. limine-snapper-sync is licensed GPL-3.0, the packaging GPL-3.0-or-later. Changes: [CHANGELOG.md](CHANGELOG.md).

## Made with an LLM

Claude, a large language model (LLM) from Anthropic, wrote the packaging and its documentation. limine-snapper-sync itself is the work of its authors. The maintainer set the direction and made the decisions.
