# switch 2 toolchain with nx2-imgui and dear imgui, see README.md

FROM docker.io/devkitpro/devkita64:20260219 AS base

# drako3d is built with these
FROM base AS drakotools
ARG DRAKOTOOLS_COMMIT=6569f54518b6cea88ef59c1b9486b3d163d31313
RUN apt-get update && \
    apt-get install -y --no-install-recommends bison build-essential flex meson && \
    rm -rf /var/lib/apt/lists/*
RUN git clone https://github.com/ouncebrew/drakotools /src/drakotools && \
    cd /src/drakotools && \
    git checkout ${DRAKOTOOLS_COMMIT} && \
    meson setup build --prefix=/opt/ounce-tools && \
    ninja -C build install

FROM base
ARG DEVKITA64_VERSION=r30-1
ARG GCC_VERSION=16.1.0-1
ARG BINUTILS_VERSION=2.46.0-1
ARG LIBOUNCE_VERSION=20261127-1
ARG OUNCE_FINGERPRINT=DFEAE7FA965D1E6C0D41D4D75DB9FDBFA4A4DE29

# the base image has gcc 15, libounce is built with gcc 16
RUN packages=https://pkg.devkitpro.org/packages && arch=$(uname -m) && \
    dkp-pacman -U --noconfirm \
        ${packages}/linux/${arch}/devkita64-binutils-${BINUTILS_VERSION}-${arch}.pkg.tar.zst \
        ${packages}/linux/${arch}/devkita64-gcc-${GCC_VERSION}-${arch}.pkg.tar.zst \
        ${packages}/devkitA64-${DEVKITA64_VERSION}-any.pkg.tar.zst

# ounce-devkit's install.sh also gets devkitPro's package lists, which their server often refuses on GitHub
RUN packages=https://pkg.ouncebrew.org && \
    curl -fsSLo /tmp/ounce.gpg ${packages}/ounce.gpg && \
    dkp-pacman-key --add /tmp/ounce.gpg && \
    dkp-pacman-key --lsign-key ${OUNCE_FINGERPRINT} && \
    rm /tmp/ounce.gpg && \
    dkp-pacman -U --noconfirm \
        ${packages}/libounce-${LIBOUNCE_VERSION}-any.pkg.tar.zst

# the versions from here on aren't at the top, or a new one would build the toolchain above again
# kaihen 1.0.0 has no package of libkaihen
ARG KAIHEN_VERSION=1.0.0
RUN git clone --depth 1 -b ${KAIHEN_VERSION} https://github.com/ouncebrew/kaihen /src/kaihen && \
    make -C /src/kaihen/libkaihen install && \
    rm -rf /src/kaihen

ARG DRAKO3D_COMMIT=7ee3311e7ae37d00ce0a40429d74455b90400a3a
COPY --from=drakotools /opt/ounce-tools /opt/ounce-tools
RUN git clone https://github.com/ouncebrew/drako3d /src/drako3d && \
    cd /src/drako3d && \
    git checkout ${DRAKO3D_COMMIT} && \
    PATH=/opt/ounce-tools/bin:$PATH make -j4 && \
    make install && \
    rm -rf /src/drako3d

ARG IMGUI_VERSION=v1.93.1
RUN git clone --depth 1 -b ${IMGUI_VERSION} https://github.com/ocornut/imgui /opt/imgui
ENV IMGUI_DIR=/opt/imgui

ARG NX2_IMGUI_VERSION=v0.13.0
RUN git clone --depth 1 -b ${NX2_IMGUI_VERSION} https://github.com/capibawa/nx2-imgui /opt/nx2-imgui
ENV NX2_IMGUI_DIR=/opt/nx2-imgui

WORKDIR /work
