# Shared settings for TunkiOS build scripts. Source, don't execute.
# Override any of these in the environment or in scripts/local.env (gitignored).

TUNKI_REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ -f "$TUNKI_REPO_DIR/scripts/local.env" ] && . "$TUNKI_REPO_DIR/scripts/local.env"

# Big stuff (source ~100GB+, chroot, build output) lives outside the git repo on the 2TB HDD.
: "${TUNKI_WORK:=/mnt/br/tunki-work}"
: "${DEPOT_TOOLS:=$TUNKI_WORK/depot_tools}"

# openFyde manifest branch and the matching upstream Chromium OS release branch.
# (openFyde rNNN-dev tracks release-RNNN-*.B; see openfyde/manifest chromiumos.xml.)
: "${OPENFYDE_BRANCH:=r150-dev}"
: "${CROS_BRANCH:=release-R150-16700.B}"
: "${CROS_SRC:=$TUNKI_WORK/${OPENFYDE_BRANCH%-dev}}"

# overlay-scarlet was deleted from ChromiumOS before R119; R118 is the last branch that has it.
: "${SCARLET_BRANCH:=release-R118-15604.B}"

export PATH="$DEPOT_TOOLS:$PATH"
umask 022
