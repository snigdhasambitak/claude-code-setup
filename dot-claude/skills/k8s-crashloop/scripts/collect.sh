#!/usr/bin/env bash
set -euo pipefail
ns="$1" pod="$2"
kubectl -n "$ns" get pod "$pod" -o jsonpath='{range .status.containerStatuses[*]}{.name}{"\t"}{.restartCount}{"\t"}{.lastState.terminated.reason}{"\t"}{.lastState.terminated.exitCode}{"\n"}{end}'
echo "--- previous logs (last 50 lines)"
kubectl -n "$ns" logs "$pod" --previous --tail=50 --all-containers || true
echo "--- events"
kubectl -n "$ns" get events --field-selector "involvedObject.name=$pod" --sort-by=.lastTimestamp | tail -15
