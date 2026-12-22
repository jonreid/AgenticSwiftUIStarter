from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

TEST_CONFIG = ".jscpd-tests.json"
TEST_DIRECTORIES = ["AppNamePlaceholderTests", "AppNamePlaceholderCore/Tests"]


def run_jscpd(jscpd: str, output: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [jscpd, "--config", TEST_CONFIG, "--reporters", "json", "--output", str(output), *TEST_DIRECTORIES],
        capture_output=True,
        encoding="utf-8",
        errors="replace",
    )


def occurrence(side: dict) -> dict:
    return {
        "key": side["name"],
        "details": {"file": side["name"], "startLine": side["start"], "endLine": side["end"], "source": "jscpd:test-duplication"},
    }


def clone_finding(clone: dict) -> dict:
    return {
        "smell": "duplicated-code",
        "details": {"lines": clone["lines"], "tokens": clone["tokens"]},
        "issues": [occurrence(clone["firstFile"]), occurrence(clone["secondFile"])],
    }


def main(jscpd: str) -> int:
    with tempfile.TemporaryDirectory() as tmp:
        result = run_jscpd(jscpd, Path(tmp))
        report = Path(tmp) / "jscpd-report.json"
        if not report.is_file():
            sys.stderr.write(result.stderr or "jscpd wrote no report: it scanned nothing\n")
            return 1
        clones = json.loads(report.read_text(encoding="utf-8"))["duplicates"]
        print(json.dumps([clone_finding(clone) for clone in clones]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
