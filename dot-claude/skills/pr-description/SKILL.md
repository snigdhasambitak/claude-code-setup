---
name: pr-description
description: Use when writing or updating a pull request title or description. Gives the house format, the length limit and what to leave out.
---

# Pull request description

1. Read the full diff against the target branch: `git diff origin/main...HEAD`.
2. Title: imperative, under 70 characters, says what changes for the user of the code.
3. Body: one or two sentences. What was broken or missing, and the core idea of the fix.
4. Leave out: file lists, test plans, implementation names. The diff carries those.
5. If the change has a ticket, put its key at the start of the title and nowhere else.

Example:

    Retry checkout calls on 503 from the payment service

    The payment service returns 503 during deploys and checkout failed for about a minute.
    Checkout now retries idempotent calls three times with backoff.
