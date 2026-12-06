---
name: k8s-crashloop
description: Use when a Kubernetes pod is in CrashLoopBackOff, keeps restarting, or is OOMKilled. Gives the order of checks and a script that collects the evidence in one call.
---

# Pod keeps restarting

Run the collector first. It is read-only.

    scripts/collect.sh <namespace> <pod>

Then read the output in this order:

1. `lastState.terminated.reason`. `OOMKilled` means memory, not code. Compare the limit with real usage before raising it.
2. `exitCode`. 1 is usually the app, 137 is a kill, 143 is SIGTERM.
3. The previous container's logs (`--previous`), not the current one. The current one has not failed yet.
4. Events: failed probes, image pulls, mounts.

Do not change limits or probes until the cause is named and backed by the evidence above.
