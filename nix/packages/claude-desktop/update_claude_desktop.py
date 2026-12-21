import base64
import json
import re
import subprocess
import tempfile
from email.parser import Parser
from pathlib import Path


REPOSITORY = "https://downloads.claude.ai/claude-desktop/apt/stable"
PLATFORMS = {"x86_64-linux": "amd64", "aarch64-linux": "arm64"}


def releases(architecture):
    index_url = f"{REPOSITORY}/dists/stable/main/binary-{architecture}/Packages"
    index = subprocess.check_output(
        ["curl", "-fsSL", "--max-time", "30", index_url],
        text=True,
    )
    artifacts = {}
    for paragraph in index.strip().split("\n\n"):
        fields = Parser().parsestr(paragraph)
        if fields.get("Package") != "claude-desktop" or fields.get("Architecture") != architecture:
            continue
        version = fields["Version"]
        filename = f"pool/main/c/claude-desktop/claude-desktop_{version}_{architecture}.deb"
        if not re.fullmatch(r"\d+(?:\.\d+)+", version) or fields["Filename"] != filename:
            continue
        checksum = fields["SHA256"]
        if not re.fullmatch(r"[a-fA-F0-9]{64}", checksum):
            raise SystemExit(f"Invalid SHA-256 for Claude Desktop {version} ({architecture})")
        digest = base64.b64encode(bytes.fromhex(checksum)).decode("ascii")
        artifacts[version] = {"url": f"{REPOSITORY}/{filename}", "hash": f"sha256-{digest}"}
    return artifacts


def main():
    platform_releases = {system: releases(arch) for system, arch in PLATFORMS.items()}
    shared_versions = set.intersection(*(set(artifacts) for artifacts in platform_releases.values()))
    if not shared_versions:
        raise SystemExit("No Claude Desktop release is available for both Linux architectures")

    version = max(shared_versions, key=lambda label: tuple(map(int, label.split("."))))
    release = {
        "version": version,
        "artifacts": {system: artifacts[version] for system, artifacts in platform_releases.items()},
    }
    manifest = Path(__file__).with_name("claude-desktop-release.json")
    with tempfile.TemporaryDirectory(dir=manifest.parent) as staging_dir:
        staged = Path(staging_dir) / manifest.name
        staged.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")
        staged.replace(manifest)
    print(f"Pinned Claude Desktop {version}")


if __name__ == "__main__":
    main()
