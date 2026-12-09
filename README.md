# Docker images

Small container images for my homelab.

## ADB

`ghcr.io/eeekcct/adb:latest` runs an Android Debug Bridge server on Linux ARM64.
The build also publishes a `sha-<commit>` tag. GHCR package visibility controls
whether clients need credentials to pull the image.

For Kubernetes, place the ADB server in a sidecar on the node where the Android
device is connected. Mount the node's `/dev/bus/usb` into that sidecar and grant
the sidecar USB device access. A client in another container in the same Pod
can use `adb -H 127.0.0.1 -P 5037 devices`. The server listens on loopback.

Enable USB debugging and approve the key on the Android device. To reuse that
approval across Pod replacements, persist the server's `/root/.android`
directory.
