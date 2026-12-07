---
name: tests-need-db
description: The test suite needs the Postgres container running, so start it before make test
metadata:
  type: project
---

`make test` fails with "connection refused" on port 5432 when the database container is not running. It looks like a broken test but is not.

**Why:** A whole session was spent debugging test code that was fine.
**How to apply:** Before running the tests, run `docker compose up -d db` and wait for `pg_isready`. If a test fails with "connection refused", check the container first.
