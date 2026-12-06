---
name: atlassian
description: Use when reading or writing Jira issues or Confluence pages, including writing stories and acceptance criteria. Carries the site facts so no discovery call is needed, which writes are allowed through the connector, and the house style for stories.
---

# Jira and Confluence

## Site facts

- Site: `https://example.atlassian.net`
- cloudId: `00000000-0000-0000-0000-000000000000`. Pass it directly, do not look it up.

## What goes through the connector

- Reading and searching Jira and Confluence: yes.
- Jira writes (comments, transitions, new issues): yes. Jira shows only the user as the author.
- Confluence writes: no. Confluence labels connector edits as made by the assistant with the user, and the label stays on the page for good. Draft the text and give it to the user, or edit through the user's own browser session after asking.

## Writing a story

Two sections, **Context** and **Acceptance criteria**, with 3 to 5 criteria.

- Outcomes, not steps. "Orders over the limit need a second approval", not "add a check in `limits.py`".
- No file paths, branch names or commands. The reader cannot open your laptop.
- Context only carries what would be expensive to rediscover, such as an ordering constraint.

## Putting something "in the ticket"

Add a comment. Change the description only when the user says so.
