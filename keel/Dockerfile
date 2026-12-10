# keel's build of unkernel (atomiclabsnz/unkernel, branch keel): the environment of upstream's
# release workflow (.github/workflows/release.yml), as a container, so a build is local and
# reproducible without CI. Ubuntu 24.04, Zig 0.16.0, Node 26, and LLVM 22.1.8 from its release
# tarball (the version unkernel's wasm-ld is built from), checked by SHA-256. Not apt.llvm.org's
# clang 22: that is a nightly, and its commit is in the kernel's banner, so two builds hours
# apart differed (keel#44). A pinned release makes the build byte for byte the same.
#
#   docker build -t keel-unkernel-build keel
#   keel/build.sh          (runs the build in it, the tree mounted at /src)
FROM ubuntu:24.04
ARG ZIG_VERSION=0.16.0
ARG NODE_MAJOR=26
ENV DEBIAN_FRONTEND=noninteractive
ARG LLVM_VERSION=22.1.8
ARG LLVM_SHA256_ARM64=805efad2bb91cb4967fa569e0881d10c0f69c04461cf671cccbae19f547acc34
ARG LLVM_SHA256_X64=df0e1ecf16caf3489a272a5eea4eec9b0d82878f6477fa309504f918a0006384
RUN apt-get update -q && apt-get install -y -q --no-install-recommends \
      ca-certificates curl gnupg xz-utils bzip2 git make gcc g++ libc6-dev perl python3 jq file \
      cmake ninja-build flex bison bc m4 e2fsprogs erofs-utils patch meson pkg-config cpio gzip zstd \
 && rm -rf /var/lib/apt/lists/*
RUN case "$(uname -m)" in aarch64) a=ARM64; sum=$LLVM_SHA256_ARM64 ;; x86_64) a=X64; sum=$LLVM_SHA256_X64 ;; *) exit 1 ;; esac \
 && curl -fsSL -o /tmp/llvm.tar.xz "https://github.com/llvm/llvm-project/releases/download/llvmorg-${LLVM_VERSION}/LLVM-${LLVM_VERSION}-Linux-${a}.tar.xz" \
 && echo "$sum  /tmp/llvm.tar.xz" | sha256sum -c - \
 && mkdir -p /opt/llvm && tar -xJf /tmp/llvm.tar.xz -C /opt/llvm --strip-components=1 && rm /tmp/llvm.tar.xz
ENV PATH=/opt/llvm/bin:$PATH
RUN arch=$(uname -m) \
 && curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${arch}-linux-${ZIG_VERSION}.tar.xz" | tar -xJ -C /opt \
 && ln -s /opt/zig-${arch}-linux-${ZIG_VERSION}/zig /usr/local/bin/zig
RUN arch=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/') \
 && v=$(curl -fsSL https://nodejs.org/dist/index.json | jq -r "[.[] | select(.version | startswith(\"v${NODE_MAJOR}.\"))][0].version") \
 && curl -fsSL "https://nodejs.org/dist/${v}/node-${v}-linux-${arch}.tar.xz" | tar -xJ -C /usr/local --strip-components=1 \
 && npm install -g --silent pnpm@10
WORKDIR /src
