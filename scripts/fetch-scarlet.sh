#!/usr/bin/env bash
# Import the ChromiumOS "scarlet" (RK3399, Acer Chromebook Tab 10) board definition.
# It was removed from board-overlays main/R119+, so pull it from the last release branch that
# had it ($SCARLET_BRANCH), along with the parents it needs (baseboard-gru, chipset-rk3399).
# Result: vendored into this repo under overlays/, and linked into the source tree.
set -euo pipefail
. "$(dirname "$0")/env.sh"

DEST="$TUNKI_REPO_DIR/overlays"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

git clone --quiet --depth 1 --filter=blob:none --sparse -b "$SCARLET_BRANCH" \
    https://chromium.googlesource.com/chromiumos/overlays/board-overlays "$TMP/bo"
git -C "$TMP/bo" sparse-checkout set overlay-scarlet baseboard-gru chipset-rk3399
REV="$(git -C "$TMP/bo" rev-parse HEAD)"

mkdir -p "$DEST"
for d in overlay-scarlet baseboard-gru chipset-rk3399; do
    rm -rf "$DEST/$d"; cp -a "$TMP/bo/$d" "$DEST/$d"
done
echo "$SCARLET_BRANCH $REV" > "$DEST/SCARLET_UPSTREAM"
echo "Vendored scarlet overlays from $SCARLET_BRANCH ($REV) into $DEST"

# Link into the Chromium OS tree if it has been fetched. Existing real directories from the
# R150 board-overlays checkout (e.g. baseboard-gru is absent there) are never overwritten.
if [ -d "$CROS_SRC/src/overlays" ]; then
    for d in overlay-scarlet baseboard-gru chipset-rk3399; do
        if [ -e "$CROS_SRC/src/overlays/$d" ] && [ ! -L "$CROS_SRC/src/overlays/$d" ]; then
            echo "skip $d: already exists in tree"; continue
        fi
        ln -snf "$DEST/$d" "$CROS_SRC/src/overlays/$d"
    done
fi
