---
name: artifact-registry
description: Use when installing, resolving or publishing any dependency or container image at work (npm, pip, uv, Maven, Go, Helm, Docker), or when an install fails with 401, 403 or "not found". Gives the registry path per ecosystem, where the credential lives, and what a 401 really means.
---

# Company artifact registry

Everything is pulled and published through `artifacts.example.com`. Never fix a registry error by pointing a project back at a public registry.

## Paths

| Ecosystem | URL |
| --- | --- |
| npm | `https://artifacts.example.com/api/npm/npm-virtual/` |
| pip, uv | `https://artifacts.example.com/api/pypi/pypi-virtual/simple` |
| Maven | `https://artifacts.example.com/maven-virtual/` |
| Go | `https://artifacts.example.com/api/go/go-virtual` |
| Helm | `https://artifacts.example.com/helm-virtual/` |
| Docker | `docker.artifacts.example.com/<image>` |

## Credential

The token is in `~/.netrc` (mode 600). pip and uv read it, and so does `curl -n`. It is never in an environment variable, a URL or a repo, because those end up in logs and transcripts.

## Reading errors

- `401` plus `No matching distribution found` means the token expired. It does not mean the package is missing. Ask the user to log in again, then retry. Do not switch the index.
- `404` on one package with a working token means the remote proxy for that ecosystem does not exist yet. Say which ecosystem and stop.
- A lockfile in a personal project that contains `artifacts.example.com` will not install outside work. Personal projects pin the public registry in their own `.npmrc` or `uv.toml`.
