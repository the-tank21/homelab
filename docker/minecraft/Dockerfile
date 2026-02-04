FROM eclipse-temurin:21-jre-jammy

ARG UNAME=mcpi
ARG UID=1000
ARG GID=1000

LABEL org.opencontainers.image.title="paper-mc" \
    org.opencontainers.image.description="PaperMC server (Java 21)" \
    org.opencontainers.image.version="unset"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    jq \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g ${GID} ${UNAME} \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash ${UNAME} \
    && mkdir -p /data /plugins /backups \
    && chown -R ${UID}:${GID} /data /plugins /backups

WORKDIR /data

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

EXPOSE 25565/tcp 25565/udp

USER ${UNAME}

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=2 \
    CMD bash -lc 'exec 3<>/dev/tcp/127.0.0.1/25565 >/dev/null 2>&1 || exit 1'

ENTRYPOINT ["/entrypoint.sh"]