FROM ubuntu:latest AS dependency
# library versions must match host os versions 
# - websockets might be problematic
# - TODO: test installing to a clean OS version to figure out minimal dependencies
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y \    
    build-essential \
    pkg-config \
    git \
    cmake \
    rsync \
    makeself \
    python3 \
    python-is-python3 \
    gettext \
    libstdc++-12-dev \
    libasound2-dev \
    libpulse-dev \
    libglib2.0-dev \
    libglibmm-2.4-dev \
    libsndfile1-dev \
    libcurl4-gnutls-dev \
    libarchive-dev \
    liblo-dev \
    libtag1-dev \
    libvamp-sdk2v5 \
    vamp-plugin-sdk \
    librubberband-dev \
    libusb-1.0-0-dev \
    libfftw3-dev \
    libudev-dev \
    libaubio-dev \
    libpng-dev \
    libpango1.0-dev \
    libcairo2-dev \
    libpangocairo-1.0-0 \
    libxrandr-dev \
    libxinerama-dev \
    libxi-dev \
    libx11-dev \
    libxext-dev \
    libsigc++-2.0-dev \
    libcairomm-1.0-dev \
    libpangomm-1.4-dev \
    lv2-dev \
    libxml2-dev \
    libwebsockets-dev \
    libjack-jackd2-dev \
    liblrdf0-dev \
    libsamplerate0-dev \
    libserd-dev \
    libsord-dev \
    libsratom-dev \
    liblilv-dev \
    libogg-dev \
    libflac-dev \
    libboost-dev \
    libgtk-3-dev \
    libgtkmm-3.0-dev \   
    libc6-dev \
    linux-libc-dev \
    libboost-dev \
    libboost-all-dev

FROM dependency AS clone
# based on https://nightly.ardour.org/i/A_Linux_x86_64/build_log.txt
WORKDIR /app
# RUN git clone https://github.com/Ardour/ardour.git

COPY ardour /app/ardour

FROM clone AS build
WORKDIR /app/ardour
RUN ./waf configure \
    --strict \
    --prefix=/usr \
    --configdir=/etc \
    --ptformat \
    --with-backends=jack,alsa,pulseaudio,dummy \
    --libjack=weak \
    --optimize \
    --cxx17

RUN ./waf -j$(nproc)
RUN ./waf i18n -j$(nproc)

WORKDIR /app/ardour/tools/linux_packaging
RUN CACHEDIR=/var/tmp/winsrc ./build --public --harvid
RUN ./package --public --xz --singlearch --makeself
