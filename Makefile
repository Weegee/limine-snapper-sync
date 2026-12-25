# limine-snapper-sync: Arch package of limine-snapper-sync, built from source.
# Release: see the README of p94-repo (docs/entwicklung/README.md).
#
#   make dist                   reproducible tarball dist/limine-snapper-sync-VERSION.tar (first source of the PKGBUILD)
#   make check                  version and pins agree, key file holds the pinned key, every Gradle
#                               dependency has a checksum
#   make install UPSTREAM=DIR   install the built upstream checkout in DIR (used by the PKGBUILD)

NAME := limine-snapper-sync
VERSION := $(shell cat VERSION)
PKGBUILD := packaging/arch/PKGBUILD
DIST_PATHS := Makefile VERSION LICENSE files
KEY_FPR := 89280156899B7A41ECEA6ABB7C0828609116727F
META := files/verification-metadata.xml

DESTDIR ?=
UPSTREAM ?=

.PHONY: all check install clean dist

all:
	@echo "make: nothing to build; run make dist, make check or make install UPSTREAM=DIR"

check:
	@pkgver=$$(sed -n "s/^pkgver=//p" $(PKGBUILD)); \
	if [ "$$pkgver" != "$(VERSION)" ]; then \
	    echo "make: error: VERSION is $(VERSION), the PKGBUILD says $$pkgver" >&2; exit 1; fi
	@n=$$(grep -c "^sha256sums=" $(PKGBUILD)); \
	if [ "$$n" != 1 ]; then echo "make: error: the PKGBUILD needs exactly one sha256sums line" >&2; exit 1; fi
	@if grep -q "SKIP" $(PKGBUILD); then echo "make: error: the PKGBUILD must pin every source (SKIP found)" >&2; exit 1; fi
	@grep -Eq "^_commit='[0-9a-f]{40}'$$" $(PKGBUILD) || { echo "make: error: the PKGBUILD does not pin the upstream commit" >&2; exit 1; }
	@grep -q "$(KEY_FPR)" $(PKGBUILD) || { echo "make: error: the PKGBUILD does not pin the key $(KEY_FPR)" >&2; exit 1; }
	@d=$$(mktemp -d "$${TMPDIR:-/tmp}/$(NAME)-key.XXXXXX") && \
	fpr=$$(GNUPGHOME=$$d gpg --batch --quiet --show-keys --with-colons files/zesko.asc | awk -F: '$$1 == "fpr" {print $$10; exit}'); \
	$(RM) -r "$$d"; \
	if [ "$$fpr" != "$(KEY_FPR)" ]; then echo "make: error: files/zesko.asc holds $$fpr, not $(KEY_FPR)" >&2; exit 1; fi
	@grep -q '<verify-metadata>true</verify-metadata>' $(META) || { echo "make: error: $(META) does not verify metadata files" >&2; exit 1; }
	@if grep -q '<trust' $(META); then echo "make: error: $(META) exempts artifacts from verification (trust entry)" >&2; exit 1; fi
	@a=$$(grep -c '<artifact ' $(META)); s=$$(grep -c '<sha256 ' $(META)); \
	if [ "$$a" = 0 ] || [ "$$a" != "$$s" ]; then echo "make: error: $(META) has $$a artifacts and $$s checksums" >&2; exit 1; fi
	@echo "check: ok ($(NAME) $(VERSION))"

install:
	@if [ -z "$(UPSTREAM)" ]; then echo "make: error: UPSTREAM is empty" >&2; \
	    echo "  Pass the built upstream checkout: make install UPSTREAM=DIR" >&2; exit 2; fi
	install -dm755 "$(DESTDIR)/etc/boot/hooks/pre.d" "$(DESTDIR)/etc/boot/hooks/post.d" "$(DESTDIR)/usr/lib/limine"
	install -Dm644 -t "$(DESTDIR)/usr/share/doc/limine-snapper-sync" "$(UPSTREAM)/README.md" "$(UPSTREAM)/CHANGELOG.md"
	cp -a --no-preserve=ownership "$(UPSTREAM)/install/arch-linux/etc" "$(UPSTREAM)/install/arch-linux/usr" "$(DESTDIR)/"
	install -Dm755 "$(UPSTREAM)/build/native/nativeCompile/limine-snapper-sync" "$(DESTDIR)/usr/lib/limine/limine-snapper-sync"
	chmod -R u=rwX,go=rX "$(DESTDIR)"

clean:
	$(RM) -r build dist

dist:
	@if [ -z "$(ALLOW_DIRTY)" ] && [ -n "$$(git status --porcelain --untracked-files=no)" ]; then \
	    echo "make: error: the working tree has uncommitted changes; the tarball holds the last commit only." >&2; \
	    echo "  Commit them or run make dist ALLOW_DIRTY=1." >&2; \
	    exit 1; \
	fi
	@mkdir -p dist
	@git -c tar.umask=0022 archive --format=tar --prefix=$(NAME)-$(VERSION)/ --mtime="1970-01-01 00:00:00 +0000" \
	    -o dist/$(NAME)-$(VERSION).tar 'HEAD^{tree}' -- $(DIST_PATHS) && \
	(cd dist && sha256sum $(NAME)-$(VERSION).tar > $(NAME)-$(VERSION).tar.sha256) && \
	echo "$$(cut -d' ' -f1 dist/$(NAME)-$(VERSION).tar.sha256)  dist/$(NAME)-$(VERSION).tar"
