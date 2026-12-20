#!/usr/bin/env bash
# Build an image inside the cros_sdk chroot.
# Usage: build.sh [--board amd64-openfyde|scarlet] [--setup-only]
set -euo pipefail
. "$(dirname "$0")/env.sh"
BOARD=amd64-openfyde; SETUP_ONLY=0
while [ $# -gt 0 ]; do
    case "$1" in
        --board) BOARD="$2"; shift 2 ;;
        --setup-only) SETUP_ONLY=1; shift ;;
        *) echo "unknown arg $1" >&2; exit 2 ;;
    esac
done
cd "$CROS_SRC"
cros_sdk --create    # no-op if chroot exists

# openFyde's required SDK setup (see openfyde/overlays/overlay-fydroid-host/README.md):
# 1) patch chromite/chromiumos-overlay (termina DLC allowlist, fydroid-host SDK overlay, ...). Idempotent.
"$CROS_SRC/src/overlays/overlay-fydroid-host/system-patches/apply-patches.sh"
# 2) install host tools (mesa build tools; checkpolicy/secilc named explicitly, since the unversioned deps of the meta-package keep 2.7, which caps policy version at 32, but Android 13 needs 33). Once.
STAMP="$CROS_SRC/.tunki-host-tools-done"
if [ ! -e "$STAMP" ]; then
    cros_sdk -- sudo emerge -uj update-host-tools sys-apps/checkpolicy sys-apps/secilc sys-libs/libsepol  # setools stays on the preserved old libsepol; its @preserved-rebuild fails against 3.9 and is not needed
    touch "$STAMP"
fi
[ -d "$CROS_SRC/out/build/$BOARD" ] || cros_sdk -- setup_board --board="$BOARD"
# openFyde r150 forces kernel-5_4 in its make.conf while overlay-reven enables kernel-6_12;
# virtual/linux-sources needs exactly one. Pick the kernel here without editing openFyde's overlay.
: "${TUNKI_KERNEL:=6_12}"
# Extra board USE flags, e.g. TUNKI_USE_EXTRA="-kvm_host" to drop Crostini/crosvm.
: "${TUNKI_USE_EXTRA:=}"
# NB: don't write make.conf.user -- in the sysroot it is a symlink to the *host's* /etc.
PUSE="$CROS_SRC/out/build/$BOARD/etc/portage/package.use"
sudo mkdir -p "$PUSE"
echo "*/* -kernel-5_4 kernel-$TUNKI_KERNEL $TUNKI_USE_EXTRA" | sudo tee "$PUSE/tunki-kernel" >/dev/null
if [ "$SETUP_ONLY" = 0 ]; then
    cros_sdk -- cros build-packages --board="$BOARD"
    cros_sdk -- cros build-image --board="$BOARD" --no-enable-rootfs-verification test
fi
