# shellcheck shell=bash
TEST_OUTPUT=$(mktemp)
trap 'rm -f "$TEST_OUTPUT"' EXIT

run_and_report() {
  echo "▶️ Running $TESTS_LABEL tests..."
  if ! "$@" > "$TEST_OUTPUT" 2>&1; then
    report_failure
    exit 1
  fi
  if has_warnings; then
    report_warnings
    exit 1
  fi
  passed_verdict
}

failure_verdict() {
  if grep -q "Test run.*failed\|Test Suite.*failed\|recorded an issue" "$TEST_OUTPUT"; then
    echo "❌ $TESTS_LABEL tests failed."
  else
    echo "❌ $TESTS_LABEL build failed."
  fi
}

has_warnings() {
  print_warnings > /dev/null
}

print_warnings() {
  grep "recorded a warning" "$TEST_OUTPUT"
}

warnings_verdict() {
  echo "❌ $TESTS_LABEL tests recorded warnings. Warnings fail the build."
}

passed_verdict() {
  echo "✅ All $TESTS_LABEL tests passed: $(count_tests) tests."
}

count_tests() {
  awk '
    /Executed [0-9]+ tests?/ {
      xctest=$2
    }
    match($0, /Test run with [0-9]+ tests?/) {
      split(substr($0, RSTART, RLENGTH), words, " ")
      swift=words[4]
    }
    END {
      print xctest+swift+0
    }
  ' "$TEST_OUTPUT"
}
