#!/usr/bin/env bash
set -euo pipefail

main() {
    require_tools swiftformat swiftlint shellcheck
    require_staged_changes "Nothing staged to commit"
    collect_staged_swift
    format_staged_swift
    require_staged_changes "⚠️ Nothing to commit after formatting"
    lint_staged_scripts
    lint_staged_swift
    ./build_release.sh
    ./test_core.sh
}

require_tools() {
    local tool
    for tool in "$@"; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            echo "$tool not found. Install it with: brew install $tool" >&2
            exit 1
        fi
    done
}

require_staged_changes() {
    if git diff --cached --quiet; then
        echo "$1"
        exit 1
    fi
}

collect_staged_swift() {
    local file
    staged_swift=()
    while IFS= read -r file; do
        staged_swift+=("$file")
    done < <(git diff --cached --name-only --diff-filter=d -- '*.swift' | grep -v '/ThirdParty/' || true)
}

format_staged_swift() {
    (( ${#staged_swift[@]} )) || return 0
    swiftlint lint --fix --force-exclude --quiet "${staged_swift[@]}"
    swiftformat "${staged_swift[@]}"
    git add -- "${staged_swift[@]}"
}

lint_staged_scripts() {
    git diff --cached --name-only -z --diff-filter=d -- '*.sh' | xargs -0 -r shellcheck -x
}

lint_staged_swift() {
    (( ${#staged_swift[@]} )) || return 0
    swiftlint lint --force-exclude --quiet --strict "${staged_swift[@]}"
    ./cpd.sh
}

main "$@"
