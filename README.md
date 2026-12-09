# Docker images

Container images built by a shared workflow.

## ADB

`ghcr.io/eeekcct/adb:latest` runs an Android Debug Bridge server on Linux AMD64 and ARM64.
The build also publishes a `sha-<commit>` tag. GHCR package visibility controls
whether clients need credentials to pull the image.

For Kubernetes, place the ADB server in a sidecar on the node where the Android
device is connected. Mount the node's `/dev/bus/usb` into that sidecar and grant
the sidecar USB device access. A client in another container in the same Pod
can use `adb -H 127.0.0.1 -P 5037 devices`. The server listens on loopback.

Enable USB debugging and approve the key on the Android device. To reuse that
approval across Pod replacements, persist the server's `/root/.android`
directory.

## speech.cpp

`ghcr.io/eeekcct/speech-cpp` packages the CPU CLI and HTTP server for Linux AMD64 and ARM64. Model files are not included. Mount a compatible GGUF read-only and supply its path to `speech serve`. Keep the unauthenticated HTTP service on a trusted network.

## Adding an image

1. Put the Dockerfile in a top-level directory named after the GHCR image.
2. Add one entry to [images.json](images.json), using the directory name for `image`.
3. To enable a smoke test, set `smoke_test` to a shell script path relative to
   the repository root, for example `example/smoke-test.sh`. The script takes
   the built image tag as its first argument and runs on both platforms.
   It must pass before publishing.

Pull requests build images whose directories or configured smoke tests changed.
A push to `main` publishes the changed images to GHCR. Each selected image is
built on native Linux AMD64 and ARM64 runners. Changes to the shared CI or
`images.json` rebuild all images, as does a manual run on `main`.
