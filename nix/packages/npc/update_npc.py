import base64
import json
import re
import subprocess
import tempfile
from pathlib import Path


RELEASE_URL = "https://artifactory.nebius.dev/artifactory/npc/release"
PLATFORMS = {
    "aarch64-darwin": "darwin/arm64",
    "x86_64-darwin": "darwin/x86_64",
    "aarch64-linux": "linux/arm64",
    "x86_64-linux": "linux/x86_64",
}


def curl(*args):
    return subprocess.check_output(
        ["curl", "--fail", "--silent", "--show-error", "--max-time", "30", *args],
        text=True,
    )


def main():
    version = curl(f"{RELEASE_URL}/stable").strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise SystemExit("Artifactory returned an invalid stable npc version")

    artifacts = {}
    for system, platform in PLATFORMS.items():
        url = f"{RELEASE_URL}/{version}/{platform}/npc"
        headers = curl("--head", url)
        checksum = re.search(r"^x-checksum-sha256:[ \t]*([0-9a-f]{64})[ \t]*$", headers, re.I | re.M)
        if checksum is None:
            raise SystemExit(f"Artifactory did not return a SHA-256 checksum for {system}")

        digest = base64.b64encode(bytes.fromhex(checksum[1])).decode("ascii")
        artifacts[system] = {"url": url, "hash": f"sha256-{digest}"}

    manifest = Path(__file__).with_name("npc-release.json")
    release = {"version": version, "artifacts": artifacts}
    with tempfile.TemporaryDirectory(dir=manifest.parent) as staging_dir:
        staged_manifest = Path(staging_dir) / manifest.name
        staged_manifest.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")
        staged_manifest.replace(manifest)

    print(f"Pinned Nebius npc {version}")


if __name__ == "__main__":
    main()
