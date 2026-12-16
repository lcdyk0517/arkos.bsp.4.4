#!/usr/bin/env bash
# Build both battery variants and refresh the DTBs already mapped by the OS.
set -euo pipefail
cd "$(dirname "$0")"
export ARCH=arm64 CROSS_COMPILE="${CROSS_COMPILE:-aarch64-linux-gnu-}"
console=${CONSOLE_DIR:-../arkos4clone/boot/dArkOS/consoles}
dtbs=arch/arm64/boot/dts/rockchip
dest=$console/dtb/4.4.189
jobs=${JOBS:-$(nproc)}
test -d "$dest/dtbo"
test -f .config || make clone_defconfig
make -j"$jobs" Image dtbs
tmp=$(mktemp -d)
drivers=(rk817_battery.c rk817_charger.c)
for file in "${drivers[@]}"; do
    cp -p "drivers/power/$file" "$tmp/$file"
done
restore_drivers() {
    for file in "${drivers[@]}"; do
        cp "$tmp/$file" "drivers/power/$file"
    done
}
trap 'restore_drivers; rm -rf -- "$tmp"' EXIT
cp arch/arm64/boot/Image "$tmp/fix"
for file in "${drivers[@]}"; do
    cp ".github/workflows/original/$file" drivers/power/
done
make -j"$jobs" Image
cp arch/arm64/boot/Image "$tmp/original"
restore_drivers
make -j"$jobs" Image
dtc -@ -I dts -O dtb -o "$tmp/oc.dtbo" "$dtbs/rk3326-oc-voltage.dtso"
for target in "$dest"/*/*.dtb; do
    cp "$dtbs/${target##*/}" "$target"
done
cp "$tmp/oc.dtbo" "$dest/dtbo/rk3326-oc-voltage.dtbo"
cp "$tmp/fix" "$console/kernel/arkos4clone_fix/Image"
cp "$tmp/original" "$console/kernel/original/Image"
