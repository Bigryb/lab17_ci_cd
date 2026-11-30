import hashlib
import json
import os
import sys

from datetime import datetime, timezone
from pathlib import Path


def calculate_sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def create_manifest(directory):
    firmware = directory / "firmware.bin"

    if not firmware.is_file():
        sys.exit("ERROR: Firmware not found")

    checksum = calculate_sha256(firmware)

    repository = os.environ["GITHUB_REPOSITORY"]
    tag = os.environ["GITHUB_REF_NAME"]
    commit = os.environ["GITHUB_SHA"]

    firmware_url = (
        f"https://github.com/{repository}"
        f"/releases/download/{tag}/firmware.bin"
    )

    manifest = {
        "version": tag.removeprefix("v"),
        "platform": "STM32F103",
        "board": "Blue Pill",
        "firmware": "firmware.bin",
        "format": "bin",
        "firmware_url": firmware_url,
        "size_bytes": firmware.stat().st_size,
        "hash_algorithm": "SHA256",
        "sha256": checksum,
        "commit": commit,
        "build_time": datetime.now(timezone.utc).isoformat()
    }

    manifest_path = directory / "manifest.json"

    manifest_path.write_text(
        json.dumps(manifest, indent=4) + "\n",
        encoding="utf-8"
    )

    print("OTA manifest generated successfully")
    print(manifest_path.read_text(encoding="utf-8"))


def verify_firmware(directory):
    manifest = json.loads(
        (directory / "manifest.json").read_text(
            encoding="utf-8"
        )
    )

    firmware = directory / "firmware.bin"

    expected_hash = manifest["sha256"]
    actual_hash = calculate_sha256(firmware)

    print("OTA firmware verification")
    print(f"Version: {manifest['version']}")
    print(f"Platform: {manifest['platform']}")
    print(f"Expected SHA256: {expected_hash}")
    print(f"Actual SHA256:   {actual_hash}")
    print(f"Size: {firmware.stat().st_size} bytes")

    if expected_hash != actual_hash:
        sys.exit("ERROR: SHA256 mismatch!")

    if firmware.stat().st_size != manifest["size_bytes"]:
        sys.exit("ERROR: Firmware size mismatch!")

    print("SUCCESS: Firmware integrity verified")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(
            "Usage: python3 ota.py create|verify DIRECTORY"
        )

    command = sys.argv[1]
    directory = Path(sys.argv[2])

    if command == "create":
        create_manifest(directory)
    elif command == "verify":
        verify_firmware(directory)
    else:
        sys.exit("ERROR: Unknown command")
