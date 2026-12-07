FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    debootstrap \
    dosfstools \
    e2fsprogs \
    file \
    g++ \
    gdisk \
    mtools \
    ovmf \
    pkg-config \
    qemu-system-x86 \
    qt6-base-dev \
    socat \
    systemd \
    systemd-boot \
    systemd-boot-efi \
    systemd-ukify \
    util-linux \
    uuid-runtime \
    xz-utils \
    zstd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
ENTRYPOINT ["/bin/bash"]
