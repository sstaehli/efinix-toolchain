FROM ubuntu:24.04

ARG EFINITY_VERSION=2026.2

# Avoid interactive dialog during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install locales package if necessary (depends on the base image)
RUN apt-get update && apt-get autoremove -y --purge && apt-get install -y \
   locales

# Generate the desired locale
RUN locale-gen en_US.UTF-8

RUN apt-get update && apt-get autoremove -y --purge && apt-get install -y \
    bzip2 \
    libgl1 \
    libegl1 \
    libfontconfig1 \
    libglib2.0-0 \
    libdbus-1-3 \
    libgssapi-krb5-2 \
    libxcb-cursor0 \
    libnss3 \
    libasound2t64 \
    libxkbfile1 \
    libxcb-xinerama0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-render-util0 \
    libxcb-shape0 \
    libxkbcommon-x11-0 \
    libxdamage1 \
    openjdk-11-jre \
    x11-utils \
    x11-xserver-utils \
    xvfb \
    dbus \
    dbus-x11 \
    gosu

RUN --mount=type=bind,source=./,target=/mnt/setup/ \
    mkdir -p /tools/efinity && \
    tar -xjvf /mnt/setup/efinity-${EFINITY_VERSION}*.tar.bz2 -C /tools/ && \
    rm -f \
        /tools/efinity/${EFINITY_VERSION}/lib/libstdc++.so \
        /tools/efinity/${EFINITY_VERSION}/lib/libstdc++.so.6 \
        /tools/efinity/${EFINITY_VERSION}/lib/libstdc++.so.6.0.32 && \
    chmod -R a+rwX /tools/efinity

ENV QT_XCB_GL_INTEGRATION=none \
    LIBGL_ALWAYS_SOFTWARE=1 \
    QT_QUICK_BACKEND=software \
    QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-gpu"

ENV EFINITY_VERSION=${EFINITY_VERSION}

# Entry point setup
COPY entrypoint.sh /
ADD https://github.com/krallin/tini/releases/download/v0.19.0/tini /usr/local/bin/tini
RUN chmod +x /usr/local/bin/tini
ENTRYPOINT ["/usr/local/bin/tini", "--", "/entrypoint.sh"]
CMD ["bash"]