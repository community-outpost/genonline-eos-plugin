# SPDX-License-Identifier: MIT
# Checks the pinned SHA-256 of the EOS SDK zip, unpacks it and checks that it holds the files of a target.
#
# python unpack_eos_sdk.py <zip> <expected sha256> <destination folder> <x86|x64|linux-x64>
#
# The script prints no file list, so the SDK contents never reach the build log.

import hashlib
import sys
import zipfile
from pathlib import Path

LIBRARIES = {
    "x86": ["Bin/EOSSDK-Win32-Shipping.dll", "Lib/EOSSDK-Win32-Shipping.lib"],
    "x64": ["Bin/EOSSDK-Win64-Shipping.dll", "Lib/EOSSDK-Win64-Shipping.lib"],
    "linux-x64": ["Bin/libEOSSDK-Linux-Shipping.so"],
}


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as file:
        for block in iter(lambda: file.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def main() -> int:
    if len(sys.argv) != 5 or sys.argv[4] not in LIBRARIES:
        print("usage: unpack_eos_sdk.py <zip> <expected sha256> <destination folder> <x86|x64|linux-x64>", file=sys.stderr)
        return 2
    archive = Path(sys.argv[1])
    expected = sys.argv[2].strip().lower()
    destination = Path(sys.argv[3])
    architecture = sys.argv[4]
    required_files = ["Include/eos_sdk.h", *LIBRARIES[architecture]]

    if not archive.is_file():
        print(f"The package holds no {archive.name}", file=sys.stderr)
        return 1
    actual = sha256_of(archive)
    if actual != expected:
        print(f"{archive.name} has SHA-256 {actual}, expected {expected}", file=sys.stderr)
        return 1
    print(f"{archive.name} matches its pinned SHA-256")

    destination.mkdir(parents=True, exist_ok=True)
    root = destination.resolve()
    with zipfile.ZipFile(archive) as content:
        for member in content.infolist():
            # Every entry must land inside the destination folder.
            if not (root / member.filename).resolve().is_relative_to(root):
                print("The EOS SDK zip holds a path outside its folder", file=sys.stderr)
                return 1
        content.extractall(root)

    missing = [name for name in required_files if not (root / name).is_file()]
    if missing:
        print(f"The EOS SDK lacks {', '.join(missing)} for {architecture}", file=sys.stderr)
        return 1
    print(f"The EOS SDK for {architecture} is ready")
    return 0


if __name__ == "__main__":
    sys.exit(main())
