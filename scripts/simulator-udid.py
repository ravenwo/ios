#!/usr/bin/env python3
"""Prints the UDID of an available iPhone simulator.

The newest iOS runtime wins, then the last iPhone name in that runtime.
scripts/build.sh test and the Build iOS workflow use this to pick a
destination that exists on the current Mac or runner.
"""

import json
import subprocess
import sys


def main():
    result = subprocess.run(
        ["xcrun", "simctl", "list", "devices", "available", "-j"],
        check=True,
        capture_output=True,
        text=True,
    )
    data = json.loads(result.stdout)
    choices = []
    for runtime, devices in data.get("devices", {}).items():
        if ".iOS-" not in runtime:
            continue
        version = runtime.rsplit("iOS-", 1)[1].replace("-", ".")
        try:
            key = tuple(int(part) for part in version.split("."))
        except ValueError:
            key = (0,)
        for device in devices:
            if device.get("isAvailable") and device.get("name", "").startswith("iPhone"):
                choices.append((key, device["name"], device["udid"]))
    if not choices:
        print(
            "simulator-udid.py: no iPhone simulator is available. Install an iOS Simulator runtime in Xcode.",
            file=sys.stderr,
        )
        return 1
    choices.sort()
    print(choices[-1][2])
    return 0


if __name__ == "__main__":
    sys.exit(main())
