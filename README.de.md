# limine-snapper-sync
English: [README.md](README.md)

Arch-Linux-Paket von [limine-snapper-sync](https://gitlab.com/Zesko/limine-snapper-sync) (Snapper-Snapshots als Limine-Booteinträge), aus dem Quelltext gebaut, für x86_64.

## Installation

Voraussetzung: die Paketquelle p94, eingerichtet mit dem Paket `p94-client` ([p94-repo](https://github.com/Weegee/p94-repo)).

1. Paket installieren:

   ```fish
   sudo pacman -S p94/limine-snapper-sync
   ```

2. Installiertes Paket prüfen:

   ```fish
   pacman -Q limine-snapper-sync
   ```

   ```text
   limine-snapper-sync 1.33.3-1
   ```

`p94/` wählt dieses Paket auch dann, wenn eine andere Paketquelle eines mit gleichem Namen hat. Einrichtung und Bedienung: `/usr/share/doc/limine-snapper-sync/README.md` (von Upstream).

## Selbst bauen

Du brauchst `base-devel`, `git`, etwa 6 GB freien Arbeitsspeicher und etwa 500 MB Downloads:

```fish
make dist
mkdir -p ~/Temp/limine-snapper-sync-build
cp dist/limine-snapper-sync-*.tar packaging/arch/PKGBUILD ~/Temp/limine-snapper-sync-build
env -C ~/Temp/limine-snapper-sync-build makepkg -s
```

## Was der Bau prüft

- Quelltext von Upstream: ein fester Commit, benannt durch ein Tag, das mit dem Schlüssel des Autors signiert ist.
- GraalVM und Gradle: feste SHA256-Summen der Dateien aus den Upstream-Releases.
- Java-Bibliotheken und Gradle-Plugins: feste SHA256-Summen in `files/verification-metadata.xml`.

## Updates

Eine neue Upstream-Version braucht ein neues Release dieses Pakets. limine-snapper-sync steht unter GPL-3.0, die Paketierung unter GPL-3.0-or-later. Änderungen: [CHANGELOG.md](CHANGELOG.md).

## Mit einem LLM erstellt

Claude, ein großes Sprachmodell (LLM) von Anthropic, hat die Paketierung und ihre Doku geschrieben. limine-snapper-sync selbst stammt von seinen Autoren. Der Maintainer gab die Richtung vor und traf die Entscheidungen.
