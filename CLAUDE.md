# limine-snapper-sync

Arch package of limine-snapper-sync (https://gitlab.com/Zesko/limine-snapper-sync), built from source with Gradle and
GraalVM native-image, published through the package repository p94 (`Weegee/p94-repo`). No own software: only
packaging. The package name is the one of the AUR, CachyOS and chaotic-aur: keep it. Replaces the package of chaotic-aur.

- p94-hig applies: documentation part for README, README.de.md and CHANGELOG; messages of the Makefile follow
  the text part.
- Language: code, file names and commit messages English; README.md English, README.de.md German.
- Version: `VERSION` is the upstream version. A change of the packaging alone raises `pkgrel` in
  `packaging/arch/PKGBUILD`; the tag is then `v1.33.3-2`. The CI accepts a tag equal to `pkgver` or to `pkgver-pkgrel`.
- `limine-mkinitcpio-hook` is a sibling repository with the same recipe and toolchain: update both together.

## Update to a new upstream version

1. Set `VERSION` and `pkgver`, reset `pkgrel=1`, set `_commit` to the commit of the upstream tag.
2. Pin the SHA256 of the git source (`makepkg -g` in a copy of `packaging/arch` prints it).
3. Toolchain: take `_graalvm`, `_jdk` from the AUR recipe, `_gradle` from the Arch package `gradle`; pin both
   SHA256 from the upstream release.
4. Regenerate `files/verification-metadata.xml`: in a fresh clone of the tag, with the pinned GraalVM as
   `JAVA_HOME` and `GRAALVM_HOME` and a new, empty `GRADLE_USER_HOME`, run the pinned
   `gradle --no-daemon --write-verification-metadata sha256 clean nativeCompile`. Read the diff: a changed
   checksum of an unchanged version is an alarm, not an update.
5. Compare the file list and dependencies with the chaotic-aur package.
6. `make check`, commit, `make dist`, pin the SHA256 of the tarball, commit, build with
   `~/Projekte/Linux/p94-repo/ci/vorpruefen.sh --build .`.

- Run the build only with 6 GB of free memory and inside `systemd-run --user -p MemoryMax=6G`.
- Never run the binary for a test with unknown arguments: it then updates the boot entries. `--remove` without IDs
  only prints a hint.
- Signing key: `files/zesko.asc` (from https://gitlab.com/Zesko.gpg); the fingerprint is pinned in PKGBUILD and
  Makefile.
- Release: see the README of p94-repo (`docs/entwicklung/README.md`). There is no `p94-publish.yml` workflow here:
  after `gh release create`, start `publish.yml` in p94-repo by hand with `gh workflow run`.
