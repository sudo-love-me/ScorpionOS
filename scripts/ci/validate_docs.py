#!/usr/bin/env python3
"""Validate Markdown links, CSV structure, and requirement/test traceability."""
import csv
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
ERRORS = 0
PASSED_COMMIT = re.compile(r"^[0-9a-fA-F]{40}$")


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


def validate_traceability(requirements_path, tests_path):
    """Return traceability errors without mutating either register."""
    errors = []
    try:
        with requirements_path.open(encoding="utf-8-sig", newline="") as stream:
            requirement_rows = list(csv.DictReader(stream))
        with tests_path.open(encoding="utf-8-sig", newline="") as stream:
            test_rows = list(csv.DictReader(stream))
    except (OSError, UnicodeError, csv.Error) as exc:
        return [f"cannot read requirement/test registers: {exc}"]

    requirement_ids = set()
    for line, row in enumerate(requirement_rows, 2):
        requirement_id = (row.get("requirement_id") or "").strip()
        if not requirement_id:
            errors.append(f"{requirements_path}: row {line}: blank requirement_id")
            continue
        if requirement_id in requirement_ids:
            errors.append(f"{requirements_path}: row {line}: duplicate requirement_id {requirement_id}")
        requirement_ids.add(requirement_id)

    seen_test_ids = set()
    for line, row in enumerate(test_rows, 2):
        test_id = (row.get("test_id") or "").strip()
        if not test_id:
            errors.append(f"{tests_path}: row {line}: blank test_id")
        elif test_id in seen_test_ids:
            errors.append(f"{tests_path}: row {line}: duplicate test_id {test_id}")
        seen_test_ids.add(test_id)

        raw_requirement_ids = (row.get("requirement_ids") or "").strip()
        linked_ids = [item.strip() for item in raw_requirement_ids.split(";") if item.strip()]
        if not linked_ids:
            errors.append(f"{tests_path}: row {line}: no requirement_ids linked")
        for requirement_id in linked_ids:
            if requirement_id not in requirement_ids:
                errors.append(
                    f"{tests_path}: row {line}: unknown requirement_id {requirement_id}"
                )

        result = (row.get("result") or "").strip().casefold()
        if result == "passed":
            evidence = (row.get("evidence") or "").strip()
            commit = (row.get("commit") or "").strip()
            if not evidence:
                errors.append(f"{tests_path}: row {line}: Passed test has no evidence")
            if not PASSED_COMMIT.fullmatch(commit):
                errors.append(
                    f"{tests_path}: row {line}: Passed test commit must be a 40-character Git SHA"
                )
    return errors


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

    requirements_path = ROOT / "docs/requirements/requirements.csv"
    tests_path = ROOT / "docs/verification/TEST_REGISTER.csv"
    if not requirements_path.is_file():
        fail("docs/requirements/requirements.csv: required register is missing")
    if not tests_path.is_file():
        fail("docs/verification/TEST_REGISTER.csv: required register is missing")
    if requirements_path.is_file() and tests_path.is_file():
        for error in validate_traceability(requirements_path, tests_path):
            fail(error)

    if ERRORS:
        print(f"Documentation validation failed: {ERRORS} error(s).", file=sys.stderr)
        return 1
    print("CSV structure, Markdown links, and requirement/test traceability passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
