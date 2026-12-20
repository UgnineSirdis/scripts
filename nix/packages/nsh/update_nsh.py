import base64
import json
import re
import subprocess
import tempfile
from pathlib import Path


ARTIFACTORY = "https://artifactory.nebius.dev/artifactory"
RELEASE_PATH = "security-tooling/nsh/release"
PLATFORMS = {
    "aarch64-darwin": "darwin-arm64",
    "aarch64-linux": "linux-arm64",
    "x86_64-linux": "linux-amd64",
}


def curl(*args):
    return subprocess.check_output(
        ["curl", "--fail", "--silent", "--show-error", "--max-time", "30", *args],
        text=True,
    )


def main():
    storage_url = f"{ARTIFACTORY}/api/storage/{RELEASE_PATH}"
    latest = json.loads(curl(f"{storage_url}?lastModified"))
    release_path = latest["uri"].removeprefix(f"{storage_url}/")
    version = release_path.split("/", 1)[0]
    if not re.fullmatch(r"\d+\.\d+\.\d+\+[a-f0-9]+", version):
        raise SystemExit("Artifactory returned an invalid NSH release label")

    artifacts = {}
    for system, platform in PLATFORMS.items():
        url = f"{ARTIFACTORY}/{RELEASE_PATH}/{version}/{platform}/nsh"
        metadata = json.loads(curl(f"{storage_url}/{version}/{platform}/nsh"))
        digest = bytes.fromhex(metadata["checksums"]["sha256"])
        if len(digest) != 32:
            raise SystemExit(f"Artifactory returned an invalid NSH SHA-256 checksum for {system}")
        hash_value = base64.b64encode(digest).decode("ascii")
        artifacts[system] = {"url": url, "hash": f"sha256-{hash_value}"}

    manifest = Path(__file__).with_name("nsh-release.json")
    release = {"version": version, "artifacts": artifacts}
    with tempfile.TemporaryDirectory(dir=manifest.parent) as staging_dir:
        staged_manifest = Path(staging_dir) / manifest.name
        staged_manifest.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")
        staged_manifest.replace(manifest)

    print(f"Pinned Nebius NSH {version}")


if __name__ == "__main__":
    main()
