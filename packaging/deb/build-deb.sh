#!/bin/sh
# Builds the Debian package of PxStation Linux (architecture "all": pure Python, the
# libraries come from the distribution). No root and no debhelper needed:
#
#   packaging/deb/build-deb.sh            -> dist/pxstation-linux_<version>_all.deb
#   packaging/deb/build-deb.sh --lint     ... and checks it with lintian
#
# Layout installed by the package (the same as install.sh, under /usr):
#   /usr/share/pxstation-linux/          program files (pxstation, bin, data)
#   /usr/bin/pxstation-linux             launcher (symlink)
#   /usr/share/applications, icons/hicolor, metainfo, man/man1, doc/pxstation-linux
set -eu

SRC=$(cd "$(dirname "$0")/../.." && pwd)
HERE="$SRC/packaging/deb"
APP_ID=org.linuxspiceclient.LinuxSpiceClient
NAME=pxstation-linux
VERSION=$(sed -n 's/^VERSION = "\(.*\)"$/\1/p' "$SRC/pxstation/__init__.py")
[ -n "$VERSION" ] || { echo "VERSION non trovata in pxstation/__init__.py" >&2; exit 1; }

# Reproducible: timestamps from the last commit, when there is one.
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git -C "$SRC" log -1 --format=%ct 2>/dev/null || date +%s)}
export SOURCE_DATE_EPOCH
DATE_RFC=$(LC_ALL=C date -u -d "@$SOURCE_DATE_EPOCH" -R)
DATE_MAN=$(LC_ALL=C date -u -d "@$SOURCE_DATE_EPOCH" +%Y-%m-%d)

BUILD="$SRC/build/deb"
ROOT="$BUILD/$NAME"
DIST="$SRC/dist"
DEB="$DIST/${NAME}_${VERSION}_all.deb"

rm -rf "$BUILD"
umask 022
mkdir -p "$ROOT/DEBIAN" "$DIST"
chmod 755 "$BUILD" "$ROOT" "$ROOT/DEBIAN"

# Program files
PREFIX="$ROOT/usr/share/$NAME"
mkdir -p "$PREFIX/data" "$ROOT/usr/bin"
cp -r "$SRC/pxstation" "$SRC/bin" "$PREFIX/"
cp -r "$SRC/data/icons" "$SRC/data/locale" "$PREFIX/data/"
find "$PREFIX" -name '__pycache__' -type d -prune -exec rm -rf {} +
find "$PREFIX" -name '*.pyc' -delete
ln -s "../share/$NAME/bin/$NAME" "$ROOT/usr/bin/$NAME"

# Desktop integration
mkdir -p "$ROOT/usr/share/applications" "$ROOT/usr/share/metainfo"
sed "s|@EXEC@|$NAME|" "$SRC/data/$APP_ID.desktop.in" > "$ROOT/usr/share/applications/$APP_ID.desktop"
cp "$SRC/data/$APP_ID.metainfo.xml" "$ROOT/usr/share/metainfo/"
for dir in "$SRC"/data/icons/hicolor/*/apps; do
    size=$(basename "$(dirname "$dir")")
    mkdir -p "$ROOT/usr/share/icons/hicolor/$size/apps"
    cp "$dir/$NAME.png" "$ROOT/usr/share/icons/hicolor/$size/apps/"
done

# Manual page and documentation
mkdir -p "$ROOT/usr/share/man/man1" "$ROOT/usr/share/doc/$NAME"
sed -e "s|@VERSION@|$VERSION|" -e "s|@DATE@|$DATE_MAN|" "$HERE/$NAME.1" | gzip -9n > "$ROOT/usr/share/man/man1/$NAME.1.gz"
cp "$HERE/copyright" "$ROOT/usr/share/doc/$NAME/copyright"
gzip -9n > "$ROOT/usr/share/doc/$NAME/changelog.gz" <<EOF
$NAME ($VERSION) unstable; urgency=medium

  * Release $VERSION. See README.md for the changes.

 -- Luca Maroglio <231690357+LucaMaroglio@users.noreply.github.com>  $DATE_RFC
EOF

# Permissions: directories and the launcher 755, everything else 644
find "$ROOT/usr" -type d -exec chmod 755 {} +
find "$ROOT/usr" -type f -exec chmod 644 {} +
chmod 755 "$PREFIX/bin/$NAME"

# Control files
SIZE=$(du -sk --apparent-size "$ROOT/usr" | cut -f1)
sed -e "s|@VERSION@|$VERSION|" -e "s|@SIZE@|$SIZE|" "$HERE/control.in" > "$ROOT/DEBIAN/control"
install -m 755 "$HERE/postinst" "$HERE/prerm" "$ROOT/DEBIAN/"
(cd "$ROOT" && find usr -type f -printf '%P\n' | LC_ALL=C sort | sed 's|^|usr/|' | xargs md5sum) > "$ROOT/DEBIAN/md5sums"
chmod 644 "$ROOT/DEBIAN/control" "$ROOT/DEBIAN/md5sums"
find "$ROOT" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +

dpkg-deb --root-owner-group -Zxz --build "$ROOT" "$DEB" >/dev/null
echo "Pacchetto: $DEB"

if [ "${1:-}" = "--lint" ]; then
    if command -v lintian >/dev/null 2>&1; then
        lintian --info "$DEB" || true
    else
        echo "lintian non è installato: controllo saltato."
    fi
fi
