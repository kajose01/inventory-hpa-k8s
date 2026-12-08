#!/usr/bin/env bash
# Median and range across runs. Usage: summary.sh 4 5 6
set -Eeuo pipefail
cd "$(dirname "$0")/runs"
python3 - "$@" <<'PY'
import re, sys, statistics as st
keys = {"scale-up began": r"SCALE-UP began at \+(\d+)s", "desired=10": r"DESIRED reached 10 at \+(\d+)s",
        "all 10 ready": r"ALL 10 READY at \+(\d+)s", "scale-down began": r"SCALE-DOWN began at \+(\d+)s",
        "back to 3": r"BACK TO MIN: 3 replicas at \+(\d+)s", "success %": r"success=([\d.]+)%",
        "latency median ms": r"median=(\d+)", "latency p95 ms": r"p95=(\d+)"}
rows = {k: [] for k in keys}
for n in sys.argv[1:]:
    t = open(f"run-{n}/timing.log").read()
    for k, rx in keys.items():
        m = re.search(rx, t)
        if m: rows[k].append(float(m.group(1)))
print(f"runs: {', '.join(sys.argv[1:])}")
for k, v in rows.items():
    if v: print(f"{k:18s} median={st.median(v):g}  range={min(v):g}-{max(v):g}  n={len(v)}")
PY
