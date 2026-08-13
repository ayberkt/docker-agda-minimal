FROM debian:bookworm-slim AS builder

RUN apt-get update
RUN apt-get install -y --no-install-recommends ghc cabal-install build-essential libgmp-dev zlib1g-dev
RUN cabal update
RUN cabal v2-install -foptimize-heavily --ghc-options="-O" Agda-2.8.0

RUN cp "$(command -v agda)" /agda && \
    strip /agda

FROM debian:bookworm-slim

COPY --from=builder /agda /usr/local/bin/agda

ENTRYPOINT ["bash"]
