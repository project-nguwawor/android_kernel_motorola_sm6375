#!/bin/bash
#
# Test build kernel (khusus device Fogos)
#

set -eo pipefail
SECONDS=0 # builtin bash timer

DEVICE="fogos"
IMAGE="out/arch/arm64/boot/Image"

export ARCH=arm64
export KBUILD_BUILD_USER=runner
export KBUILD_BUILD_HOST=github@workflows
# Menyesuaikan path clang dengan direktori hasil clone di GitHub Actions
export PATH="${PWD}/clang/bin:$PATH"

# Bersihkan hasil build lama (.config tetap ada)
if [[ $1 = "-c" || $1 = "--clean" ]]; then
	make O=out clean
fi

echo -e "\nStarting compilation for $DEVICE...\n"

if ! make -j"$(nproc)" \
	O=out \
	ARCH=arm64 \
	LLVM=1 \
	LLVM_IAS=1 \
	CROSS_COMPILE=aarch64-linux-gnu- \
	CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
	Image dtbs 2>&1 | tee build.log; then
	echo -e "\n[ERROR] Build gagal. Baris error:"
	grep -nE 'error:|\*\*\*' build.log | head -n 20 || true
	exit 1
fi

if [ ! -f "$IMAGE" ]; then
	echo -e "\n[ERROR] $IMAGE tidak ditemukan."
	exit 1
fi

echo -e "\n[OK] Build berhasil: $IMAGE ($(du -h "$IMAGE" | cut -f1))"
echo "Selesai dalam $((SECONDS / 60)) menit $((SECONDS % 60)) detik."
