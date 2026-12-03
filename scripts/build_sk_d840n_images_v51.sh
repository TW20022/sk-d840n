#!/bin/bash
# SK-D840N (ZX279133, legacy U-Boot) image assembly.
# V5.1: fixed kernel cmdline (jffs2 root) and jffs2 compressor (-x lzma).
# Run inside WSL: bash /mnt/c/.../build_sk_d840n_images_v51.sh
set -e
T=/home/opc/sk73-build
K=$T/build_dir/target-aarch64_cortex-a53_musl/linux-zte_zx279133/linux-7.3.7
R=$T/build_dir/target-aarch64_cortex-a53_musl/root-zte
OUT=${OUT_DIR:-/home/opc/v51-output}
BOARD=skyworth_sk-d840n
PREFIX=immortalwrt-zte-zx279133-skyworth_sk-d840n
VER=${VER:-r5.1-6d205677}

mkdir -p "$OUT"
rm -f "$OUT"/*

echo "=== 1) uImage ==="
gzip -9 -c "$K/arch/arm64/boot/Image" > "$OUT/v51-Image.gz"
"$T/staging_dir/host/bin/mkimage" -A arm64 -O linux -T kernel -C gzip \
    -a 0x80200000 -e 0x80200000 -n "V5.1 Linux 7.3.7" \
    -d "$OUT/v51-Image.gz" "$OUT/$PREFIX-uImage"
ls -la "$OUT/$PREFIX-uImage"

echo "=== 2) rootfs.jffs2 (zlib/rtime only; lzma type 0x08 unsupported by kernel) ==="
"$T/staging_dir/host/bin/mkfs.jffs2" \
    -r "$R" -o "$OUT/$PREFIX-rootfs.jffs2" \
    -e 0x20000 -n -s 0x1000 -x lzma --squash-uids 2>/dev/null || \
"$T/staging_dir/host/bin/mkfs.jffs2" \
    -r "$R" -o "$OUT/$PREFIX-rootfs.jffs2" \
    -e 0x20000 -n -s 0x1000 -x lzma

echo "=== 3) dtb.bin ==="
cp "$K/arch/arm64/boot/dts/zte/zx279133-sk-d840n.dtb" "$OUT/$PREFIX-dtb.bin"

echo "=== 4) sysupgrade.tar ==="
TMP=$(mktemp -d)
mkdir -p "$TMP/sysupgrade-$BOARD/CONTROL"
cp "$OUT/$PREFIX-rootfs.jffs2" "$TMP/sysupgrade-$BOARD/root"
cp "$OUT/$PREFIX-uImage" "$TMP/sysupgrade-$BOARD/kernel"
cp "$OUT/$PREFIX-dtb.bin" "$TMP/sysupgrade-$BOARD/dtb"
printf '%s\n' "$BOARD" > "$TMP/sysupgrade-$BOARD/CONTROL/board"
(cd "$TMP" && tar cf "$OUT/sysupgrade.tar" "sysupgrade-$BOARD")
rm -rf "$TMP"

echo "=== 5) fwtool metadata -> sysupgrade.bin ==="
mkdir -p "$T/tmp"
cat > "$T/tmp/.metadata-v51.json" <<EOF
{
  "supported_devices": ["skyworth,sk-d840n", "zte,133"],
  "version": {
    "dist": "ImmortalWrt",
    "version": "25.12.1",
    "revision": "$VER",
    "target": "zte/zx279133",
    "board": "skyworth_sk-d840n"
  }
}
EOF
cp "$OUT/sysupgrade.tar" "$OUT/$PREFIX-sysupgrade.bin"
"$T/staging_dir/host/bin/fwtool" -I "$T/tmp/.metadata-v51.json" "$OUT/$PREFIX-sysupgrade.bin"

echo "=== 6) sha256 ==="
cd "$OUT" && sha256sum "$PREFIX-uImage" "$PREFIX-rootfs.jffs2" "$PREFIX-dtb.bin" "$PREFIX-sysupgrade.bin" | tee sha256sums.txt

echo "=== DONE ==="
