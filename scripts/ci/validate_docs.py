#!/usr/bin/env python3
"""Validate Markdown local links and CSV structure without assuming optional registers."""
import csv
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
ERRORS = 0


def fail(message):
    global ERRORS
    ERRORS += 1
    print(f"ERROR: {message}", file=sys.stderr)


def validate_csv(path):
    try:
        with path.open(encoding="utf-8-sig", newline="") as stream:
            reader = csv.reader(stream)
            header = next(reader, None)
            if not header or any(not cell.strip() for cell in header):
                fail(f"{path.relative_to(ROOT)}: missing or blank CSV header")
                return
            if len(set(header)) != len(header):
                fail(f"{path.relative_to(ROOT)}: duplicate CSV header fields")
                return
            for line, row in enumerate(reader, 2):
                if len(row) != len(header):
                    fail(f"{path.relative_to(ROOT)}:{line}: expected {len(header)} columns, got {len(row)}")
    except (OSError, UnicodeError, csv.Error, StopIteration) as exc:
        fail(f"{path.relative_to(ROOT)}: {exc}")


def validate_links(path):
    pattern = re.compile(r"!?(?:\[[^\]\n]*\])\((<[^>\n]+>|[^)\s]+)\)")
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError) as exc:
        fail(f"{path.relative_to(ROOT)}: {exc}")
        return
    visible = []
    fenced = False
    for line in lines:
        if line.lstrip().startswith(("~~~", "```")):
            fenced = not fenced
            continue
        if not fenced:
            visible.append(line)
    for match in pattern.finditer("\n".join(visible)):
        raw = match.group(1).strip("<>")
        if raw.startswith(("https://", "http://", "mailto:", "tel:")):
            continue
        parsed = urlsplit(raw)
        if parsed.scheme or raw.startswith("//"):
            continue
        destination = unquote(parsed.path)
        target = (path.parent / destination).resolve() if destination else path.resolve()
        try:
            target.relative_to(ROOT)
        except ValueError:
            fail(f"{path.relative_to(ROOT)}: link escapes repository: {raw}")
            continue
        if not target.exists():
            fail(f"{path.relative_to(ROOT)}: missing target: {raw}")


def main():
    for path in sorted(ROOT.rglob("*.csv")):
        if ".git" not in path.parts and "target" not in path.parts:
            validate_csv(path)
    for path in sorted(ROOT.rglob("*.md")):
        if ".git" not in path.parts and "target" not in path.parts:
            validate_links(path)
    if ERRORS:
        print(f"Documentation validation failed: {ERRORS} error(s).", file=sys.stderr)
        return 1
    print("CSV structure and local Markdown links passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
