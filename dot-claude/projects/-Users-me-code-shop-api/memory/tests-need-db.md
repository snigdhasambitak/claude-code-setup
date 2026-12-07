---
name: tests-need-db
description: The test suite needs the Postgres container running, so start it before make test
---

`make test` fails with "connection refused" on port 5432 when the database container is not running.

**Why:** A whole session was spent debugging test code that was fine.
**How to apply:** Run `docker compose up -d db` before the tests. On "connection refused", check the container first.
