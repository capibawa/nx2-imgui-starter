# switch 2 toolchain with nx2-imgui and dear imgui, see README.md

FROM docker.io/devkitpro/devkita64:20260219
ARG DEVKITA64_VERSION=r30-1
ARG GCC_VERSION=16.1.0-1
ARG BINUTILS_VERSION=2.46.0-1
ARG LIBOUNCE_VERSION=20261127-1
ARG LIBKAIHEN_VERSION=20261201.1-1
ARG OUNCE_DEVKIT_COMMIT=707bcc9f2ce4042bd34eff03b6d3f7eb2670aa2b

# the base image has gcc 15, libounce is built with gcc 16
RUN packages=https://pkg.devkitpro.org/packages && arch=$(uname -m) && \
    dkp-pacman -U --noconfirm \
        ${packages}/linux/${arch}/devkita64-binutils-${BINUTILS_VERSION}-${arch}.pkg.tar.zst \
        ${packages}/linux/${arch}/devkita64-gcc-${GCC_VERSION}-${arch}.pkg.tar.zst \
        ${packages}/devkitA64-${DEVKITA64_VERSION}-any.pkg.tar.zst

# install.sh adds the signing key, but it always takes the newest packages
RUN packages=https://pkg.ouncebrew.org && \
    curl -fsSLo /tmp/install.sh https://raw.githubusercontent.com/ouncebrew/ounce-devkit/${OUNCE_DEVKIT_COMMIT}/install.sh && \
    sh /tmp/install.sh && \
    rm /tmp/install.sh && \
    dkp-pacman -U --noconfirm \
        ${packages}/libounce-${LIBOUNCE_VERSION}-any.pkg.tar.zst \
        ${packages}/libkaihen-${LIBKAIHEN_VERSION}-any.pkg.tar.zst

# not at the top, or a new version here would build everything above again
ARG IMGUI_VERSION=v1.93.1
RUN git clone --depth 1 -b ${IMGUI_VERSION} https://github.com/ocornut/imgui /opt/imgui
ENV IMGUI_DIR=/opt/imgui

ARG NX2_IMGUI_VERSION=v0.9.0
RUN git clone --depth 1 -b ${NX2_IMGUI_VERSION} https://github.com/capibawa/nx2-imgui /opt/nx2-imgui
ENV NX2_IMGUI_DIR=/opt/nx2-imgui

WORKDIR /work
