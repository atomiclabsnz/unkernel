# keel's build of unkernel (atomiclabsnz/unkernel, branch keel): the environment of upstream's
# release workflow (.github/workflows/release.yml), as a container, so a build is local and
# reproducible without CI. Ubuntu 24.04, clang/lld/llvm 22 from apt.llvm.org, Zig 0.16.0, Node 26.
#
#   docker build -t keel-unkernel-build keel
#   keel/build.sh          (runs the build in it, the tree mounted at /src)
FROM ubuntu:24.04
ARG ZIG_VERSION=0.16.0
ARG NODE_MAJOR=26
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -q && apt-get install -y -q --no-install-recommends \
      ca-certificates curl gnupg xz-utils bzip2 git make gcc g++ libc6-dev perl python3 jq file \
      cmake ninja-build flex bison bc m4 e2fsprogs erofs-utils patch meson pkg-config cpio gzip zstd \
 && install -d -m 0755 /etc/apt/keyrings \
 && curl -fsSL https://apt.llvm.org/llvm-snapshot.gpg.key > /etc/apt/keyrings/apt.llvm.org.asc \
 && echo "deb [signed-by=/etc/apt/keyrings/apt.llvm.org.asc] http://apt.llvm.org/noble/ llvm-toolchain-noble-22 main" > /etc/apt/sources.list.d/llvm-22.list \
 && apt-get update -q && apt-get install -y -q --no-install-recommends clang-22 lld-22 llvm-22 \
 && rm -rf /var/lib/apt/lists/*
ENV PATH=/usr/lib/llvm-22/bin:$PATH
RUN arch=$(uname -m) \
 && curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${arch}-linux-${ZIG_VERSION}.tar.xz" | tar -xJ -C /opt \
 && ln -s /opt/zig-${arch}-linux-${ZIG_VERSION}/zig /usr/local/bin/zig
RUN arch=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/') \
 && v=$(curl -fsSL https://nodejs.org/dist/index.json | jq -r "[.[] | select(.version | startswith(\"v${NODE_MAJOR}.\"))][0].version") \
 && curl -fsSL "https://nodejs.org/dist/${v}/node-${v}-linux-${arch}.tar.xz" | tar -xJ -C /usr/local --strip-components=1 \
 && npm install -g --silent pnpm@10
WORKDIR /src
