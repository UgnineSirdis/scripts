import fcntl
import os
from pathlib import Path
import subprocess
import tempfile


PROFILE_SOURCE = Path("@profile_source@")
PROFILE_TARGET = Path("@profile_target@")
PARSER = "/usr/sbin/apparmor_parser"
LOCK = Path("/run/nix-google-chrome-apparmor.lock")


def load_profile(path, action="--replace"):
    subprocess.run([PARSER, action, "--skip-read-cache", str(path)], check=True)


def install_profile():
    with tempfile.NamedTemporaryFile(
        dir=PROFILE_TARGET.parent, prefix=".nix-google-chrome-", delete=False
    ) as staged:
        candidate = Path(staged.name)

    try:
        candidate.write_bytes(PROFILE_SOURCE.read_bytes())
        candidate.chmod(0o644)
        load_profile(candidate)
        try:
            candidate.replace(PROFILE_TARGET)
        except OSError:
            # Restore the active policy if the new file could not be installed.
            if PROFILE_TARGET.exists():
                load_profile(PROFILE_TARGET)
            else:
                load_profile(candidate, action="--remove")
            raise
    finally:
        candidate.unlink(missing_ok=True)


def main():
    if os.geteuid() != 0:
        raise SystemExit("Run this installer with sudo.")
    with LOCK.open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        install_profile()
    print(f"Loaded the Google Chrome AppArmor profile at {PROFILE_TARGET}")


if __name__ == "__main__":
    main()
