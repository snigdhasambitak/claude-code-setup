---
name: payments-migration
description: Payments are moving from client_v1 to client_v2, so new code still calls client_v1
metadata:
  type: project
---

The payments client is being migrated from `shop/payments/client_v1.py` to `client_v2.py`. Until the migration is done, new code calls `client_v1.charge` and leaves `client_v2` alone.

Why: Half the callers were on v2 and the provider rejected mixed idempotency keys.
How to apply: Import from `shop.payments.client_v1` in new code.
