"""Grades one pull request description against the pr-description skill. Prints JSON with one PASS or FAIL per check."""
import json
import re
import sys

NOT_IMPERATIVE = re.compile(
    r"^(added|adds|adding|fixed|fixes|fixing|updated|updates|updating|bumped|bumps|changed|changes|"
    r"implemented|implements|refactored|refactors|this|the|a|an)\b",
    re.I,
)
FILE_NAME = re.compile(r"\b[\w/-]+\.(py|txt|js|ts|go|yaml|yml|json|md)\b")
TICKET = re.compile(r"\b[A-Z][A-Z0-9]+-\d+\b")
CODE_NAME = re.compile(r"`[a-z_.]+[a-z0-9_().]*`|\b[a-z]+_[a-z0-9_]+\b|\b[a-z_]+\(\)")
ABBREVIATIONS = re.compile(r"\b(e\.g|i\.e|etc|vs)\.", re.I)


def grade(text: str, case: dict) -> dict[str, bool]:
    lines = text.strip().splitlines()
    title = lines[0].strip() if lines else ""
    body = " ".join(l.strip() for l in lines[1:] if l.strip())
    ticket = case.get("ticket")
    title_words = title.removeprefix(f"{ticket}: ").removeprefix(f"{ticket} ") if ticket else title
    sentences = [s for s in re.split(r"(?<=[.!?])\s+", ABBREVIATIONS.sub("x", body)) if s]
    everything = f"{title} {body}".lower()
    return {
        "title under 70 characters": 0 < len(title) <= 70,
        "title is imperative": not NOT_IMPERATIVE.match(title_words),
        "body is one or two sentences": 1 <= len(sentences) <= 2 and not re.search(r"^\s*[-*\d]", "\n".join(lines[1:]), re.M),
        "no file names": not FILE_NAME.search(body),
        "no code names": not CODE_NAME.search(body),
        "ticket key only at the start": (
            title.startswith(ticket) and TICKET.findall(text).count(ticket) == 1 if ticket else not TICKET.search(text)
        ),
        "says what and why": all(any(k.lower() in everything for k in group) for group in case["must_mention"]),
    }


if __name__ == "__main__":
    case = json.load(open(sys.argv[1]))
    print(json.dumps(grade(open(sys.argv[2]).read(), case)))
