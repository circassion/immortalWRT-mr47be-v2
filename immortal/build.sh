#!/usr/bin/env bash
#
# Reproducible build for the Mercusys MR47BE V2 (IPQ5332) — ImmortalWrt.
#
# The image is built from the ImmortalWrt tree (branch `owrt`) at the pinned
# commit below, with the MR47BE sources that live in this directory.
#
# Usage:
#   ./immortal/build.sh
#   WORK=/path/to/work JOBS=8 ./immortal/build.sh
#   VERSION_NUMBER=my-tag VERSION_CODE=my-code ./immortal/build.sh
#
set -euo pipefail

BASE_COMMIT="3b220d26471ebcdf6083d0d2dcded7886ed8c36f"
IMMORTAL_REPO="${IMMORTAL_REPO:-https://github.com/VIKINGYFY/immortalwrt.git}"
BRANCH="${BRANCH:-owrt}"
WORK="${WORK:-$PWD/immortalwrt-mr47be}"
JOBS="${JOBS:-$(nproc)}"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="target/linux/qualcommbe"

log() { printf '\n==> %s\n' "$*"; }

# ---------------------------------------------------------------- 1) ağaç
if [ ! -d "$WORK/.git" ]; then
	log "ImmortalWrt ağacı klonlanıyor: $WORK"
	git clone --filter=blob:none --branch "$BRANCH" "$IMMORTAL_REPO" "$WORK"
fi

cd "$WORK"
log "Pinned commit'e geçiliyor: $BASE_COMMIT"
git fetch origin "$BASE_COMMIT" 2>/dev/null || true
git checkout --detach "$BASE_COMMIT"

# ------------------------------------------------- 2) MR47BE dosyaları
log "MR47BE dosyaları kopyalanıyor"
mkdir -p "$TARGET/patches-6.18" "$TARGET/dts" "$TARGET/image" \
         "$TARGET/ipq53xx/base-files" \
         package/network/mr47be-die-switch \
         feeds/packages/net/mdio-tools/patches

cp -f "$HERE"/patches/*.patch "$TARGET/patches-6.18/"
cp -f "$HERE/$TARGET/config-6.18"              "$TARGET/config-6.18"
cp -f "$HERE/$TARGET/dts/ipq5332-mr47be-v2.dts" "$TARGET/dts/"
cp -f "$HERE/$TARGET/image/ipq53xx.mk"          "$TARGET/image/"
cp -rf "$HERE/$TARGET/ipq53xx/base-files/."     "$TARGET/ipq53xx/base-files/"

# QCA8084 switch-mode bring-up (paket)
cp -f "$HERE"/package/network/mr47be-die-switch/Makefile \
      package/network/mr47be-die-switch/Makefile
rm -rf package/network/mr47be-die-switch/files
cp -rf "$HERE"/package/network/mr47be-die-switch/files \
      package/network/mr47be-die-switch/files

# mdio register access for the QCA8084 PHY (feed paketi)
cp -f "$HERE"/feeds/packages/net/mdio-tools/Makefile \
      feeds/packages/net/mdio-tools/Makefile
cp -f "$HERE"/feeds/packages/net/mdio-tools/patches/100-qca8084-atomic.patch \
      feeds/packages/net/mdio-tools/patches/

# ------------------------------------------------------------ 3) yapılandırma
log "config.seed uygulanıyor ve make defconfig çalıştırılıyor"
cp -f "$HERE/config.seed" .config
make defconfig

# ------------------------------------------------------------ 4) derleme
log "Derleme: nice -n 5 make -j$JOBS"
nice -n 5 make -j"$JOBS" V=s "$@"

log "Çıktı: $WORK/bin/targets/qualcommbe/ipq53xx/"
ls -la "$WORK/bin/targets/qualcommbe/ipq53xx/" | grep mr47be || true
