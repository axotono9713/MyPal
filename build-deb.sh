#!/usr/bin/env bash
set -euo pipefail

SRC_BIN="$HOME/.local/bin/mypal"
PKG_ROOT="$HOME/mypal-deb/pkg-root"
DST_BIN="$PKG_ROOT/data/data/com.termux/files/usr/bin/mypal"
CONTROL="$PKG_ROOT/DEBIAN/control"

if [[ ! -f "$SRC_BIN" ]]; then
  echo "Missing $SRC_BIN" >&2
  exit 1
fi

mkdir -p "$(dirname "$DST_BIN")" "$(dirname "$CONTROL")"
cp "$SRC_BIN" "$DST_BIN"
chmod 0755 "$DST_BIN"

if [[ ! -f "$CONTROL" ]]; then
  printf '%s\n' \
    'Package: mypal' \
    'Version: 0.1.0' \
    'Architecture: all' \
    'Maintainer: local-user <local@example.invalid>' \
    'Depends: python' \
    'Description: Uncanny local terminal companion with word-bank text and unease state' \
    > "$CONTROL"
fi

sed -i 's/chmod 0644 "\$CONTROL"/chmod 0755 "$(dirname "$CONTROL")"\nchmod 0755 "$(dirname "$CONTROL")"
chmod 0644 "$CONTROL"/' ~/mypal-deb/build-deb.sh

chmod 0755 "$(dirname "$CONTROL")"
chmod 0644 "$CONTROL"

VERSION="$(awk -F': ' '/^Version:/ {print $2; exit}' "$CONTROL")"
OUT_DEB="$HOME/mypal-deb/mypal_${VERSION}_all.deb"

dpkg-deb --build --root-owner-group "$PKG_ROOT" "$OUT_DEB"
apt install -y "$OUT_DEB"
echo "Installed $OUT_DEB"
