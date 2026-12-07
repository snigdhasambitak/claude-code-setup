---
name: review-style
description: How I want code review findings written, so reviews are short and checkable
metadata:
  type: feedback
---

One comment per problem, on the exact line. Say what breaks, show the evidence, then ask a question if the intent is unclear. No summary of what the PR does, no style nitpicks.

**Why:** Long review essays got skimmed, and real bugs were missed among style comments.
**How to apply:** When reviewing, list only what breaks, loses data or removes test coverage. Draft the comments for me first, post only when I say so.
