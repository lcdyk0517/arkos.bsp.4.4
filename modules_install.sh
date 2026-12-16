#!/usr/bin/env bash
# Stage the current build without deleting the workspace lib directory.
set -euo pipefail
cd "$(dirname "$0")"
export ARCH=arm64 CROSS_COMPILE="${CROSS_COMPILE:-aarch64-linux-gnu-}"
dest=${OS_DIR:-../arkos4clone}/rootfs/dArkOS/usr/lib
test -d "$dest/modules"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
make -j"${JOBS:-$(nproc)}" modules
make INSTALL_MOD_PATH="$tmp" INSTALL_MOD_STRIP=1 modules_install
test -s "$tmp/lib/modules/4.4.189/modules.dep"
rsync -a --exclude=/build --exclude=/source "$tmp/lib/modules/4.4.189/" "$dest/modules/4.4.189/"
if [[ -d $tmp/lib/firmware ]]; then
    rsync -a "$tmp/lib/firmware/" "$dest/firmware/"
fi
