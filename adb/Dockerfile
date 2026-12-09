# syntax=docker/dockerfile:1
FROM debian:trixie-slim

LABEL org.opencontainers.image.source="https://github.com/eeekcct/docker-images"

RUN apt-get update \
    && apt-get install -y --no-install-recommends adb \
    && rm -rf /var/lib/apt/lists/*

RUN --mount=type=bind,source=build-client.sh,target=/tmp/build-client.sh \
    /bin/sh /tmp/build-client.sh

CMD ["adb", "server", "nodaemon"]
