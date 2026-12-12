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

ARG WITH_GATE_GRAPHICS=0
RUN if [ "$WITH_GATE_GRAPHICS" = 1 ]; then \
      apt-get update && apt-get install -y --no-install-recommends \
        qemu-system-gui xvfb libgl1-mesa-dri libegl-mesa0 \
        && rm -rf /var/lib/apt/lists/*; \
    fi

WORKDIR /work
ENTRYPOINT ["/bin/bash"]
