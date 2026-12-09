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

## Adding an image

1. Put the Dockerfile in a top-level directory named after the GHCR image.
2. Add one entry to the matrix in [the shared build workflow](.github/workflows/_build-images.yml).
   Use the directory name for `image`.
3. To enable a smoke test, set `smoke_test` to a shell script path relative to
   the repository root, for example `example/smoke-test.sh`. The script takes
   the built image tag as its first argument and runs on both platforms.
   It must pass before publishing.

Pull requests build every registered image on native Linux AMD64 and ARM64
runners. A push to `main` builds both architectures and publishes a shared
tag to GHCR.
