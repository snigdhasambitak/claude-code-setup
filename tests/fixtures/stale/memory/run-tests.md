---
name: run-tests
description: Run the suite with make test, not pytest directly
metadata:
  type: feedback
---

Run the tests with `make test`.

Why: The Makefile sets the flags CI uses.
How to apply: Use `make test` before saying a change is done.
