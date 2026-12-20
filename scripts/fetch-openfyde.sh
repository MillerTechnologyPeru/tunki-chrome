#!/usr/bin/env bash
# Fetch the openFyde (FydeOS open source) tree on top of upstream Chromium OS.
# Usage: fetch-openfyde.sh [-j JOBS] [--with-chromium]
set -euo pipefail
. "$(dirname "$0")/env.sh"

JOBS=8; WITH_CHROMIUM=0
while [ $# -gt 0 ]; do
    case "$1" in
        -j) JOBS="$2"; shift 2 ;;
        --with-chromium) WITH_CHROMIUM=1; shift ;;
        *) echo "unknown arg $1" >&2; exit 2 ;;
    esac
done

mkdir -p "$CROS_SRC"; cd "$CROS_SRC"
if [ ! -d .repo ]; then
    repo init -u https://chromium.googlesource.com/chromiumos/manifest.git \
        --repo-url https://chromium.googlesource.com/external/repo.git -b "$CROS_BRANCH"
fi

mkdir -p openfyde
if [ ! -d openfyde/manifest/.git ]; then
    git clone https://github.com/openFyde/manifest.git openfyde/manifest -b "$OPENFYDE_BRANCH"
else
    git -C openfyde/manifest fetch origin "$OPENFYDE_BRANCH"
    git -C openfyde/manifest checkout "$OPENFYDE_BRANCH"
    git -C openfyde/manifest pull --ff-only
fi
ln -snfr openfyde/manifest .repo/local_manifests

repo sync -j"$JOBS"

# Building Chromium from source is optional (needs 16GB+ RAM, many hours). Without it the
# build uses prebuilt chrome binaries.
if [ "$WITH_CHROMIUM" = 1 ]; then
    (cd openfyde/chromium && gclient sync)
fi
echo "Source ready in $CROS_SRC"
