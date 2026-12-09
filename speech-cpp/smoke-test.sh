#!/usr/bin/env bash
set -euo pipefail
image=$1
version=$(docker run --rm --network none --read-only "$image" --version)
[[ "$version" == 'speech.cpp 0.15.0,'* ]]
docker run --rm --network none --read-only "$image" serve --help | grep -F -- /v1/audio/speech
