FROM debian:trixie-slim

LABEL org.opencontainers.image.source="https://github.com/eeekcct/docker-images"

RUN apt-get update \
    && apt-get install -y --no-install-recommends adb \
    && rm -rf /var/lib/apt/lists/*

CMD ["adb", "server", "nodaemon"]
