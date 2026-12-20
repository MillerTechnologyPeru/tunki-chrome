#!/usr/bin/env bash
# Prepare a Debian/Ubuntu build host: packages, depot_tools, git identity check.
set -euo pipefail
. "$(dirname "$0")/env.sh"

sudo apt-get update
sudo apt-get install -y git curl xz-utils lvm2 thin-provisioning-tools \
    python3 python3-venv python3-pip pkg-config unzip squashfs-tools

mkdir -p "$TUNKI_WORK"
if [ ! -d "$DEPOT_TOOLS/.git" ]; then
    git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS"
fi

git config --global user.name  >/dev/null || echo "WARNING: set git user.name"
git config --global user.email >/dev/null || echo "WARNING: set git user.email"
# cros_sdk refuses to run as root and needs sudo.
[ "$(id -u)" -ne 0 ] || { echo "Run as a normal user with sudo, not root."; exit 1; }
echo "depot_tools: $DEPOT_TOOLS"
echo "Add to your shell profile:  export PATH=\"$DEPOT_TOOLS:\$PATH\"; umask 022"
