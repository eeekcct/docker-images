#!/usr/bin/env bash
set -euo pipefail

image="${1:?Usage: smoke-test.sh IMAGE}"
docker run --detach --name adb-smoke "$image"
trap 'docker logs adb-smoke; docker rm -f adb-smoke >/dev/null' EXIT

timeout 15s bash -c '
  until docker exec adb-smoke bash -c "true </dev/tcp/127.0.0.1/5037" 2>/dev/null; do
    sleep 1
  done
'
docker exec adb-smoke adb -H 127.0.0.1 -P 5037 devices | grep -Fx 'List of devices attached'
