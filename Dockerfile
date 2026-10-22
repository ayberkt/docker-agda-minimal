FROM debian:trixie-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates ghc cabal-install build-essential libgmp-dev zlib1g-dev libffi8 libgmp10 zlib1g
RUN cabal update
RUN git clone --depth 1 --branch v2.9.0-rc1 https://github.com/agda/agda.git /build/agda
RUN cd /build/agda && cabal v2-install -foptimise-heavily --install-method=copy --installdir=/usr/local/bin --ghc-options="-O" exe:agda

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
RUN rm -rf /var/lib/apt/lists/*

COPY --from=builder /agda /usr/local/bin/agda

ENTRYPOINT ["bash"]
