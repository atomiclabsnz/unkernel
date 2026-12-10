#!/usr/bin/env bash
# keel's build of unkernel: the kernels (UP and SMP), the base initramfs, the data disk
# template, and two bundles from the same tree:
#   vendor/build/bundle/unkernel.wasm     the lowered build (vmlinux32), as upstream publishes
#   vendor/build/bundle/unkernel64.wasm   the wasm64 build (vmlinux): memory64, Chrome only,
#                                          more than 4 GiB of guest memory (keel #32)
# Distro images are not built: they do not depend on the kernel's memory type, and keel
# stages them from the matching upstream release.
#
#   keel/build.sh            in the container (keel/Dockerfile), the tree mounted at /src
#   keel/build.sh --inside   what the container runs
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
if [ "${1:-}" != --inside ]; then
  docker build -q -t keel-unkernel-build "$root/keel" >/dev/null
  # vendor/ lives in a volume: Linux's build is case-sensitive, and the Mac's file system is not.
  exec docker run --rm -v "$root:/src" -v keel-unkernel-vendor:/src/vendor -e JOBS="${JOBS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu)}" \
    keel-unkernel-build /src/keel/build.sh --inside
fi
cd /src
git config --global --add safe.directory /src
./setup.sh --check
zig build -Doptimize=ReleaseFast
for step in toolchain binaryen kernel smp lower datadisk base; do
  echo "=== kernel/build.sh $step"
  kernel/build.sh "$step"
done
k=vendor/build/kernel; ks=vendor/build/kernel-smp; out=vendor/build/bundle
echo "=== the wasm64 bundle (as kernel/build.sh bundle_base, on vmlinux instead of vmlinux32.wasm)"
node kernel/tools/bundle.mjs "$k/vmlinux" vendor/build/initramfs/base.cpio -o "$out/unkernel64.wasm" \
  --cmdline "console=hvc0 rdinit=/init" --no-gzip --datadisk vendor/build/disk/kwdata.kwsparse.gz \
  --smp "$ks/vmlinux" --smp-patch "$ks/up64.kwpatch"
ls -l "$out"/unkernel*.wasm "$k"/vmlinux "$k"/vmlinux32.wasm
# Out of the volume, for staging.
mkdir -p /src/keel/out && cp "$out"/unkernel.wasm "$out"/unkernel64.wasm /src/keel/out/
