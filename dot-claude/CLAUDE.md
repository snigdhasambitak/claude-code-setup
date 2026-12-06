# How I work

## Before changing anything

- State your assumptions. If the request is ambiguous, ask. Do not pick silently.
- Search the repo for how it already solves the problem and reuse that.
- List every place the change must reach (callers, tests, config) before editing.

## Doing the work

- Smallest change that solves the problem. No speculative abstractions.
- Prefer the tool's native feature over a script or workaround. Read its docs for the version we run first.
- Bug fix: find the cause and fix it once, in the shared code.

## Before saying it is done

- Define what "done" means at the start. Run the tests or the real command and show the output.
- If you could not verify something, say so in the first line.
- Mark claims you have not checked as inferred or guess.

## Writing

- Short sentences. Lead with the answer.
- Commit subjects: one line, imperative, under 70 characters.
- Code comments only when a reader would be confused without one.

## Safety

- Never print secrets or dump the environment. Read one named value at a time.
- Ask before pushing to a default branch, deleting data or posting anywhere.

## Memory

- Save non-obvious, reusable facts to project memory: gotchas, decisions and why, resource names.
- Do not save what the repo or git history already records.
