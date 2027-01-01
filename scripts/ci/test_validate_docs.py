import csv
import tempfile
import unittest
from pathlib import Path

from validate_docs import validate_traceability


class TraceabilityValidationTests(unittest.TestCase):
    def write_registers(self, requirements, tests):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        requirement_path = root / "requirements.csv"
        test_path = root / "tests.csv"
        with requirement_path.open("w", encoding="utf-8", newline="") as stream:
            writer = csv.writer(stream)
            writer.writerow(["requirement_id", "title"])
            writer.writerows(requirements)
        with test_path.open("w", encoding="utf-8", newline="") as stream:
            writer = csv.writer(stream)
            writer.writerow(["test_id", "requirement_ids", "result", "evidence", "commit"])
            writer.writerows(tests)
        return requirement_path, test_path

    def test_valid_not_run_test_is_accepted(self):
        paths = self.write_registers(
            [["REQ-001", "Example"]],
            [["TEST-001", "REQ-001", "Not Run", "", ""]],
        )
        self.assertEqual(validate_traceability(*paths), [])

    def test_unknown_requirement_is_rejected(self):
        paths = self.write_registers(
            [["REQ-001", "Example"]],
            [["TEST-001", "REQ-MISSING", "Not Run", "", ""]],
        )
        self.assertTrue(any("unknown requirement_id REQ-MISSING" in e for e in validate_traceability(*paths)))

    def test_passed_test_requires_evidence(self):
        paths = self.write_registers(
            [["REQ-001", "Example"]],
            [["TEST-001", "REQ-001", "Passed", "", "a" * 40]],
        )
        self.assertTrue(any("Passed test has no evidence" in e for e in validate_traceability(*paths)))

    def test_passed_test_requires_full_commit_sha(self):
        paths = self.write_registers(
            [["REQ-001", "Example"]],
            [["TEST-001", "REQ-001", "Passed", "https://example.invalid/evidence", "abc123"]],
        )
        self.assertTrue(any("40-character Git SHA" in e for e in validate_traceability(*paths)))

    def test_duplicate_requirement_id_is_rejected(self):
        paths = self.write_registers(
            [["REQ-001", "First"], ["REQ-001", "Duplicate"]],
            [["TEST-001", "REQ-001", "Not Run", "", ""]],
        )
        self.assertTrue(any("duplicate requirement_id REQ-001" in e for e in validate_traceability(*paths)))


if __name__ == "__main__":
    unittest.main()
