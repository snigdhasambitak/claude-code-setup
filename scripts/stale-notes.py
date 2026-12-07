#!/usr/bin/env python3
"""Lists memory notes not changed in N days, grouped by the repo they belong to, as markdown."""
import os
import re
import sys
import time
from datetime import datetime


def encode(name: str) -> str:
    return re.sub(r"[^A-Za-z0-9]", "-", name)


def repo_path(folder: str) -> str | None:
    """Claude Code names a project folder after its path with every other character as '-'. Walk the disk to undo it."""
    def walk(base: str, rest: str) -> str | None:
        if not rest:
            return base
        try:
            entries = os.listdir(base)
        except OSError:
            return None
        for e in sorted(entries, key=len, reverse=True):
            enc = "-" + encode(e)
            if rest == enc or rest.startswith(enc + "-"):
                found = walk(os.path.join(base, e), rest[len(enc):])
                if found:
                    return found
        return None
    return walk("/", folder)


def last_changed(path: str, text: str) -> float:
    m = re.search(r"^modified:\s*(\S+)", text, re.M)
    if m:
        try:
            return datetime.fromisoformat(m.group(1).replace("Z", "+00:00")).timestamp()
        except ValueError:
            pass
    return os.path.getmtime(path)


def main() -> None:
    projects, days = sys.argv[1], int(sys.argv[2])
    cutoff = time.time() - days * 86400
    for folder in sorted(os.listdir(projects)):
        mem = os.path.join(projects, folder, "memory")
        if not os.path.isdir(mem):
            continue
        old = []
        for f in sorted(os.listdir(mem)):
            p = os.path.join(mem, f)
            if not f.endswith(".md") or f == "MEMORY.md":
                continue
            text = open(p, encoding="utf-8").read()
            if last_changed(p, text) < cutoff:
                old.append((f, text))
        if not old:
            continue
        print(f"# {folder}\n\nRepo: {repo_path(folder) or 'not found on this machine'}\n")
        for f, text in old:
            print(f"## {f}\n\n{text.strip()}\n")


if __name__ == "__main__":
    main()
