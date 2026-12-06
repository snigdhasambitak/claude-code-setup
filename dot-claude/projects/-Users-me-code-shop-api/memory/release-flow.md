---
name: release-flow
description: How shop-api releases, so Claude does not push images or tags by hand
metadata:
  type: project
---

A tag `vX.Y.Z` on main triggers the release workflow. It builds, scans and pushes the image, then opens the deploy PR.

**Why:** Hand-pushed images skipped the scan once.
**How to apply:** To release, propose the tag and let CI do the rest. Never `docker push`.
