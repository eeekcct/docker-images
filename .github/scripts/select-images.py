import json
import os
from pathlib import Path, PurePosixPath
import subprocess


def changed_paths():
    event = os.environ["GITHUB_EVENT_NAME"]
    base = os.environ.get("BASE_SHA")
    head = os.environ["HEAD_SHA"]
    if event not in {"pull_request", "push"} or not base or not base.strip("0"):
        return None

    # Compare the PR with its merge base and a push with its previous head.
    revision = [f"{base}...{head}"] if event == "pull_request" else [base, head]
    result = subprocess.run(
        ["git", "diff", "--name-only", "-z", "--no-renames", *revision, "--"],
        stdout=subprocess.PIPE,
        check=False,
    )
    if result.returncode != 0:
        # An unavailable comparison commit should trigger a full build.
        return None
    return set(os.fsdecode(result.stdout).split("\0")) - {""}


images = json.loads(Path("images.json").read_text())
paths = changed_paths()
shared_files = {"images.json", ".github/scripts/select-images.py"}
if paths is None or paths & shared_files or any(
    path.startswith(".github/workflows/") for path in paths
):
    selected = images
else:
    selected = []
    for image in images:
        directory = image["image"] + "/"
        smoke_test = image.get("smoke_test")
        if any(path.startswith(directory) for path in paths) or (
            smoke_test and str(PurePosixPath(smoke_test)) in paths
        ):
            selected.append(image)

print(f"has_images={json.dumps(bool(selected))}")
print(f"matrix={json.dumps({'include': selected}, separators=(',', ':'))}")
