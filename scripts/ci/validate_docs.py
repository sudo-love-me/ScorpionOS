#!/usr/bin/env python3
"""Validate ScorpionOS governance CSVs and simple inline Markdown links."""
import csv
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
FILES = {
    "requirements": (ROOT / "docs/requirements/requirements.csv",
        ["requirement_id", "title", "shall_statement", "priority", "source", "owner", "verification_method", "acceptance_criteria", "status"], "requirement_id"),
    "matrix": (ROOT / "docs/requirements/REQUIREMENTS_TRACEABILITY_MATRIX.csv",
        ["requirement_id", "requirement_title", "source_phase", "architecture_decision", "implementation_location", "related_risk_ids", "verification_method", "test_ids", "evidence", "implementation_status", "verification_status", "notes"], "requirement_id"),
    "tests": (ROOT / "docs/verification/TEST_REGISTER.csv",
        ["test_id", "requirement_ids", "procedure", "environment", "expected_result", "actual_result", "result", "evidence", "commit", "reviewer", "date"], "test_id"),
    "risks": (ROOT / "docs/security/RISK_REGISTER.csv",
        ["risk_id", "description", "cause", "impact", "likelihood", "severity", "mitigation", "owner", "due_date", "residual_risk", "status"], "risk_id"),
    "ai_work": (ROOT / "docs/ai-governance/AI_WORK_REGISTER.csv",
        ["work_id", "issue", "tool", "model", "purpose", "files", "reviewer", "tests", "security_review", "commit", "disposition", "date"], "work_id"),
}
errors = 0

def error(message):
    global errors
    errors += 1
    print("ERROR: " + message, file=sys.stderr)

def read_csv(path, header, key):
    try:
        with path.open(encoding="utf-8-sig", newline="") as stream:
            reader = csv.DictReader(stream)
            if reader.fieldnames != header:
                error(f"{path.relative_to(ROOT)}: unexpected CSV header")
                return []
            rows = list(reader)
    except (OSError, UnicodeError, csv.Error) as exc:
        error(f"{path.relative_to(ROOT)}: {exc}")
        return []
    seen = set()
    for number, row in enumerate(rows, 2):
        if None in row or any(value is None for value in row.values()):
            error(f"{path.relative_to(ROOT)}:{number}: malformed column count")
        identifier = (row.get(key) or "").strip()
        if not identifier:
            error(f"{path.relative_to(ROOT)}:{number}: blank {key}")
        elif identifier in seen:
            error(f"{path.relative_to(ROOT)}:{number}: duplicate {key} {identifier}")
        seen.add(identifier)
    return rows

def ids(value):
    return [part.strip() for part in value.split(";") if part.strip()]

def validate_registers():
    data = {name: read_csv(path, header, key) for name, (path, header, key) in FILES.items()}
    req = {row["requirement_id"] for row in data["requirements"] if row.get("requirement_id")}
    matrix = {row["requirement_id"] for row in data["matrix"] if row.get("requirement_id")}
    tests = {row["test_id"] for row in data["tests"] if row.get("test_id")}
    risks = {row["risk_id"] for row in data["risks"] if row.get("risk_id")}
    if req != matrix:
        error(f"matrix/requirements mismatch: missing={sorted(req-matrix)}, extra={sorted(matrix-req)}")
    for row in data["matrix"]:
        for test in ids(row.get("test_ids", "")):
            if test not in tests:
                error(f"matrix {row.get('requirement_id')}: unknown test {test}")
        for risk in ids(row.get("related_risk_ids", "")):
            if risk not in risks:
                error(f"matrix {row.get('requirement_id')}: unknown risk {risk}")
    for row in data["tests"]:
        for requirement in ids(row.get("requirement_ids", "")):
            if requirement not in req:
                error(f"test {row.get('test_id')}: unknown requirement {requirement}")

def validate_links():
    pattern = re.compile(r"!?(?:\[[^\]\n]*\])\((<[^>\n]+>|[^)\s]+)\)")
    for source in sorted(ROOT.rglob("*.md")):
        if ".git" in source.parts or "target" in source.parts:
            continue
        try:
            content = source.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as exc:
            error(f"{source.relative_to(ROOT)}: {exc}")
            continue
        lines, fenced = [], False
        for line in content.splitlines():
            if line.lstrip().startswith(("~~~", chr(96) * 3)):
                fenced = not fenced
                continue
            if not fenced:
                lines.append(line)
        for match in pattern.finditer("\n".join(lines)):
            raw = match.group(1).strip("<>")
            if raw.startswith(("https://", "http://", "mailto:", "tel:")):
                continue
            parsed = urlsplit(raw)
            if parsed.scheme or raw.startswith("//"):
                continue
            destination = unquote(parsed.path)
            target = (source.parent / destination).resolve() if destination else source.resolve()
            try:
                target.relative_to(ROOT)
            except ValueError:
                error(f"{source.relative_to(ROOT)}: link escapes repository: {raw}")
                continue
            if not target.exists():
                error(f"{source.relative_to(ROOT)}: missing target: {raw}")

def main():
    validate_registers()
    validate_links()
    if errors:
        print(f"Validation failed: {errors} error(s).", file=sys.stderr)
        return 1
    print("Governance CSV schemas, IDs, cross-references, and simple inline local Markdown links passed.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
