# syntax=docker/dockerfile:1
FROM debian:trixie-slim AS fetch
ARG TARGETARCH
ARG DIGITALCOIN_VERSION=28.4.1
ARG DIGITALCOIN_ARCHIVE_SHA256=e45aa59385fdc092a1cf22b88d5ba7b7fbedc96113363fa2dc3867993e249640
RUN test "$TARGETARCH" = amd64 || { echo "Digitalcoin v${DIGITALCOIN_VERSION} release is pinned for linux/amd64" >&2; exit 1; }
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/digitalcoin
RUN curl --fail --silent --show-error --location --retry 3 \
      "https://github.com/getlynx/Lynx/releases/download/v${DIGITALCOIN_VERSION}/2026-11-08.Digitalcoin.CLI.v${DIGITALCOIN_VERSION}.Debian.13.AMD.zip" \
      -o digitalcoin-cli.zip \
    && echo "${DIGITALCOIN_ARCHIVE_SHA256}  digitalcoin-cli.zip" | sha256sum --check --strict \
    && unzip -q digitalcoin-cli.zip -d /out \
    && chmod 0755 /out/digitalcoind /out/digitalcoin-cli

FROM debian:trixie-slim
ARG DIGITALCOIN_VERSION=28.4.1
LABEL org.opencontainers.image.title="Digitalcoin Core" \
      org.opencontainers.image.description="Digitalcoin Core release binary, checksum verified" \
      org.opencontainers.image.source="https://github.com/arqop/docker-digitalcoin" \
      org.opencontainers.image.documentation="https://github.com/arqop/docker-digitalcoin" \
      org.opencontainers.image.version="${DIGITALCOIN_VERSION}" \
      org.opencontainers.image.url="https://github.com/getlynx/Lynx"
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates libboost-chrono1.83.0 libboost-filesystem1.83.0 \
      libboost-program-options1.83.0 libboost-system1.83.0 libboost-thread1.83.0 \
      libevent-2.1-7t64 libevent-pthreads-2.1-7t64 libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 10001 digitalcoin \
    && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/digitalcoin --shell /usr/sbin/nologin digitalcoin \
    && mkdir -p /home/digitalcoin/.digitalcoin \
    && chown -R 10001:10001 /home/digitalcoin
COPY --from=fetch /out/digitalcoind /usr/local/bin/digitalcoind
COPY --from=fetch /out/digitalcoin-cli /usr/local/bin/digitalcoin-cli
COPY licenses/upstream-COPYING /usr/share/doc/digitalcoin/upstream-COPYING
RUN digitalcoind -version && digitalcoin-cli -version
ENV HOME=/home/digitalcoin
WORKDIR /home/digitalcoin
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/digitalcoin/.digitalcoin"]
EXPOSE 7999
HEALTHCHECK --interval=30s --timeout=10s --start-period=2m --retries=3 CMD digitalcoin-cli -datadir=/home/digitalcoin/.digitalcoin getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/digitalcoin/.digitalcoin", "-daemon=0", "-printtoconsole", "-bind=0.0.0.0", "-port=7999"]
