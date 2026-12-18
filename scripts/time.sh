#!/usr/bin/env bash
# Run a command, then write how long it took and whether it passed to results/<name>.json.
# Usage: scripts/time.sh <name> <command...>
set -uo pipefail
name=$1; shift
mkdir -p results
start=$(python3 -c 'import time; print(time.time())')
"$@"; status=$?
python3 - "$name" "$start" "$status" <<'PY'
import json, sys, time
name, start, status = sys.argv[1], float(sys.argv[2]), int(sys.argv[3])
json.dump({"name": name, "seconds": round(time.time() - start, 1), "passed": status == 0},
          open(f"results/{name}.json", "w"))
PY
exit $status
