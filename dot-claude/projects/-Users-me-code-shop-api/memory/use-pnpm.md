---
name: use-pnpm
description: This repo uses pnpm, and npm install breaks CI by adding package-lock.json
metadata:
  type: feedback
---

Install and add packages with `pnpm`, never `npm install`.

**Why:** `npm install` created a `package-lock.json` next to `pnpm-lock.yaml`, and CI failed on two lockfiles.
**How to apply:** Use `pnpm install`, `pnpm add <pkg>`, `pnpm test`. If a `package-lock.json` appears, delete it.
