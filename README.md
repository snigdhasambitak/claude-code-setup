# claude-code-setup

A working template for `~/.claude`: global instructions, skills, project memory, permission rules, and a hook that backs it all up to a private Git repo, encrypted with git-crypt and a GPG key.

Everything here is an example with invented names. Copy what you need.

Walkthrough: [AI Agents That Learn From Every Mistake: The Engineer's Setup](https://snigdhasambit.com/blog/claude-code-setup/)

## What is in it

| Path | What it is |
| --- | --- |
| `dot-claude/CLAUDE.md` | Global instructions, loaded into every session |
| `dot-claude/settings.json` | Permission rules and the `SessionEnd` hook |
| `dot-claude/skills/` | Two example skills, one with a bundled script |
| `dot-claude/projects/*/memory/` | Example project memory: an index and three notes |
| `dot-claude/sync/push.sh` | Commits and pushes allowlisted files, refuses if it sees a secret |
| `dot-claude/sync/claude-config-sync.plist` | Daily run at 18:00 on macOS (launchd) |
| `dot-claude/.gitignore` | Allowlist: ignores everything, then names what may be synced |
| `dot-claude/.gitattributes` | Encrypts everything except the ignore and attribute files |
| `scripts/startup-tokens.py` | Measures how much context each session starts with |
| `tests/test.sh` | Tests the backup, the hooks, the eval grader, the review collector and the monthly audit |
| `dot-claude/skills/artifact-registry/` | Skill for a company package registry: paths, credential, what a 401 means |
| `dot-claude/skills/atlassian/` | Skill for Jira and Confluence: site facts, confirmed writes, story format |
| `examples/feature-tests/` | A project with `AGENTS.md`, a `CLAUDE.md` that imports it, a reviewer subagent, a Stop hook that runs the tests and a hook that blocks pushes to main |
| `evals/pr-description/` | An eval for one skill: cases, a grader, a runner and a re-grader |
| `scripts/nightly-review.sh` | Reads the day's prompts and proposes memory and skill changes |
| `scripts/monthly-audit.sh` | Runs `/doctor prompt-audit` on your instructions and skills, and checks memory notes older than 30 days against today's code. Writes two reports, never edits |
| `scripts/claude-monthly-audit.plist` | Runs the audit on the 1st of each month at 09:00 on macOS (launchd) |
| `templates/` | A brief and a handoff note |

## Set it up

You need `git`, `git-crypt` and `gpg` (`brew install git-crypt gnupg`), a GPG key, and an empty private repo.

```sh
# 1. Put the template files next to your existing ~/.claude content
cp -n dot-claude/.gitignore dot-claude/.gitattributes ~/.claude/
cp -Rn dot-claude/sync ~/.claude/
# Merge CLAUDE.md, settings.json and skills/ by hand, they are examples

# 2. Turn ~/.claude into an encrypted repo
cd ~/.claude
git init -b main
git remote add origin git@github.com:<you>/claude-config.git
git-crypt init
git-crypt add-gpg-user <your GPG key fingerprint>

# 3. First sync, then check what went out
./sync/push.sh
git ls-files
```

`git ls-files` must not list `.credentials.json`, `history.jsonl`, session `.jsonl` files or `settings.local.json`.

Daily run on macOS:

```sh
cp ~/.claude/sync/claude-config-sync.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/claude-config-sync.plist
```

## Monthly audit

Memory and skills go stale: a note about a migration stays after the migration is done. Once a month, check them against the code:

```sh
bash scripts/monthly-audit.sh ~/.claude 30
```

It writes `~/claude-audits/<date>/instructions.md` (the `/doctor prompt-audit` report) and `memory.md` (keep, update or delete for each note older than 30 days, with the file and line that prove it). Both runs are read-only. You read the reports and apply what you agree with. When you keep a note, touch it so it drops off next month's list.

To run it on the 1st of each month, clone this repo to `~/claude-code-setup` (or change the path in the plist), then:

```sh
cp scripts/claude-monthly-audit.plist ~/Library/LaunchAgents/
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/claude-monthly-audit.plist
```

A scheduled job runs while you are away, so its sign-in has to last: run `claude setup-token` once and follow what it prints.

## Restore on a new machine

```sh
git clone git@github.com:<you>/claude-config.git ~/.claude
cd ~/.claude && git-crypt unlock
head -3 CLAUDE.md   # readable text, not binary
```

Import your GPG private key first. Memory folders are named after the absolute project path, so rename them if your home folder or project paths changed.

## Test

```sh
make test
```

It builds a fake home folder with a throwaway GPG key and a local bare repo as the remote, then checks the allowlist, the encryption, the secret guard, the offline retry and the restore. Needs `git`, `git-crypt`, `gpg` and `python3`.

## Run the eval

```sh
./evals/pr-description/run.sh 3      # three runs per case, writes results/<time>/report.md
./evals/pr-description/regrade.sh evals/pr-description/results/<run>   # after changing grade.py
```

It uses `claude -p` with your login and the skill as extra system prompt, with no tools.

## Nightly review

```sh
./scripts/nightly-review.sh            # today, from ~/.claude/projects
```

Proposals go to `~/.claude/proposals/<date>.md`. Nothing else is changed.

## Measure your startup context

```sh
python3 scripts/startup-tokens.py
```

Prints, per month, the median number of tokens in the first request of each session. That is what every session pays before you type anything.

## License

MIT
