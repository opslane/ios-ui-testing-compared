#!/usr/bin/env bash
# Boot the newest available iPhone simulator and print its UDID.
set -euo pipefail
udid=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devs = json.load(sys.stdin)["devices"]
ios = sorted((k for k in devs if "iOS" in k), key=lambda k: [int(x) for x in k.split("iOS-")[1].split("-")])
for rt in reversed(ios):
    for d in devs[rt]:
        if d["name"].startswith("iPhone"):
            print(d["udid"]); sys.exit()
')
xcrun simctl boot "$udid" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$udid" -b >/dev/null
echo "$udid"
