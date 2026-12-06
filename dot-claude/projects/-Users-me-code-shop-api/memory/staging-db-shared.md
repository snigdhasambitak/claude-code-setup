---
name: staging-db-shared
description: The staging database is shared by three teams, so migrations only run from CI
metadata:
  type: project
---

Staging Postgres is shared with the search and billing teams. A migration run from a laptop locked the orders table for 20 minutes once.

**Why:** Other teams' tests fail when our schema changes without warning.
**How to apply:** Never run `make migrate` against staging. Open a PR, CI runs it in the deploy job. See [[release-flow]].
