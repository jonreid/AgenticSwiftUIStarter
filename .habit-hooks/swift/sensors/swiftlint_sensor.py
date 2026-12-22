from __future__ import annotations

import json
import subprocess
import sys
from itertools import groupby
from pathlib import Path

VIOLATIONS_FOUND_EXIT_CODES = {0, 2}

SMELLS = {
    "function_body_length": "oversized-function",
    "function_parameter_count": "too-many-parameters",
    "cyclomatic_complexity": "high-complexity",
    "nesting": "deep-nesting",
    "file_length": "oversized-file",
    "closure_body_length": "oversized-block",
    "duplicate_imports": "duplicate-import",
    "todo": "warning-comment",
    "force_unwrapping": "non-null-assertion",
    "redundant_type_annotation": "redundant-type-annotation",
    "unused_import": "unused-import",
}


def run_swiftlint(swiftlint: str, files: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [swiftlint, "lint", "--reporter", "json", "--quiet", "--force-exclude", "--", *files],
        capture_output=True,
        encoding="utf-8",
        errors="replace",
    )


def project_relative(path: str) -> str:
    absolute = Path(path)
    project = Path.cwd().resolve()
    return absolute.relative_to(project).as_posix() if absolute.is_relative_to(project) else path


def smell_of(violation: dict) -> str:
    return SMELLS.get(violation["rule_id"], violation["rule_id"])


def issue(violation: dict) -> dict:
    file = project_relative(violation["file"])
    return {
        "key": file,
        "details": {
            "file": file,
            "line": violation["line"],
            "column": violation["character"],
            "message": violation["reason"],
            "source": "swiftlint:" + violation["rule_id"],
        },
    }


def findings(violations: list[dict]) -> list[dict]:
    by_smell = sorted(violations, key=smell_of)
    return [
        {"smell": smell, "details": {}, "issues": [issue(violation) for violation in group]}
        for smell, group in groupby(by_smell, key=smell_of)
    ]


def main(swiftlint: str, files: list[str]) -> int:
    result = run_swiftlint(swiftlint, files)
    if result.returncode not in VIOLATIONS_FOUND_EXIT_CODES:
        sys.stderr.write(result.stderr or f"swiftlint exited {result.returncode}\n")
        return 1
    print(json.dumps(findings(json.loads(result.stdout))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2:]))
