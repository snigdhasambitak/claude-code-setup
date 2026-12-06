"""Prints the median context size of the first request in each Claude Code session, per month."""
import glob
import json
import os
import statistics
import sys


def first_request_tokens(path: str) -> tuple[str, int] | None:
    with open(path) as f:
        for line in f:
            try:
                row = json.loads(line)
            except json.JSONDecodeError:
                continue
            msg = row.get("message")
            if row.get("type") == "assistant" and isinstance(msg, dict) and msg.get("usage"):
                u = msg["usage"]
                total = u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0) + u.get("cache_read_input_tokens", 0)
                return row.get("timestamp", "")[:7], total
    return None


def main(projects_dir: str) -> None:
    by_month: dict[str, list[int]] = {}
    for path in glob.glob(os.path.join(projects_dir, "*", "*.jsonl")):
        found = first_request_tokens(path)
        if found:
            by_month.setdefault(found[0], []).append(found[1])
    print("month    sessions  median  min")
    for month in sorted(by_month):
        v = by_month[month]
        print(f"{month}  {len(v):8}  {int(statistics.median(v)):6}  {min(v)}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/.claude/projects"))
