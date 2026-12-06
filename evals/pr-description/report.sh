#!/usr/bin/env bash
# Prints the score table for one results folder and saves it as report.md.
set -euo pipefail
OUT="$1"
python3 - "$OUT" <<'PY'
import glob, json, os, sys
rows = {os.path.basename(p)[:-5]: json.load(open(p)) for p in sorted(glob.glob(os.path.join(sys.argv[1], "*.json")))}
checks = list(next(iter(rows.values())))
passed = sum(v for r in rows.values() for v in r.values())
total = len(rows) * len(checks)
report = ["| case | " + " | ".join(checks) + " |", "|---" * (len(checks) + 1) + "|"]
report += [f"| {k} | " + " | ".join("PASS" if v else "FAIL" for v in r.values()) + " |" for k, r in rows.items()]
report.append(f"\npass rate: {passed}/{total} = {100 * passed // total}%")
open(os.path.join(sys.argv[1], "report.md"), "w").write("\n".join(report) + "\n")
print("\n".join(report))
PY
