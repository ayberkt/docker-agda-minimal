FROM debian:trixie-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends ghc cabal-install build-essential libgmp-dev zlib1g-dev libffi8 libgmp10 zlib1g
RUN cabal update
RUN cabal v2-install -foptimize-heavily --install-method=copy --installdir=/usr/local/bin --ghc-options="-O" Agda-2.8.0

RUN cp "$(command -v agda)" /agda && \
    strip --strip-unneeded /agda

FROM debian:trixie-slim AS runtime

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        wget \
        python3 \
        git \
        zlib1g \
        libtinfo6 \
        libgmp10 \
        libffi8 \
        libnuma1
RUN apt-get purge -y \
        g++-14-aarch64-linux-gnu \
        cpp-14-aarch64-linux-gnu \
        perl \
        perl-modules-5.40 \
        libperl5.40
RUN apt-get autoremove -y --purge
RUN apt-get clean
RUN rm -rf /var/lib/apt/lists/*

COPY --from=builder /agda /usr/local/bin/agda

ENTRYPOINT ["bash"]
