---
name: payment-sandbox-503
description: The payment provider sandbox is down for maintenance on Sundays and returns 503
metadata:
  type: reference
---

The sandbox returns 503 for every call on Sundays between 02:00 and 06:00 UTC. Integration tests fail in that window.

**How to apply:** Before debugging a 503 from the sandbox, check the day and time first.
