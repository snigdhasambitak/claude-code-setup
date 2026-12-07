---
name: atlassian
description: Use when reading or writing Jira issues or Confluence pages, including writing stories and acceptance criteria. Carries the site facts so no discovery call is needed, when writes need confirmation, and the house style for stories.
---

# Jira and Confluence

## Site facts

- Site: `https://example.atlassian.net`
- cloudId: `00000000-0000-0000-0000-000000000000`. Pass it directly, do not look it up.

## What goes through the connector

- Reading and searching Jira and Confluence: yes.
- Jira and Confluence writes: yes, after the user confirms each one. Show the exact text before you write.
- Before the first write on a new site, check how the page or issue history shows it. Some products show an edit made through a connector as made by the app together with the user. If the user wants edits to appear under their own name only, draft the text for them to paste, or edit in their own browser session.

## Writing a story

Two sections, **Context** and **Acceptance criteria**, with 3 to 5 criteria.

- Outcomes, not steps. "Orders over the limit need a second approval", not "add a check in `limits.py`".
- No file paths, branch names or commands. The reader cannot open your laptop.
- Context only carries what would be expensive to rediscover, such as an ordering constraint.

## Putting something "in the ticket"

Add a comment. Change the description only when the user says so.
