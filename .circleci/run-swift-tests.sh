#!/usr/bin/env bash
# CircleCI Smarter Testing adapter for SwiftPM XCTest source files.
# SwiftPM JUnit output lacks a testcase file attribute; this adds it for test splitting.

set -euo pipefail

test_atoms="${1:?Pass the discovered Swift test files}"
junit_dir="${2:?Pass the JUnit output directory}"

test_files=()
while IFS= read -r test_file; do
  [[ -n "$test_file" ]] && test_files+=("$test_file")
done < <(printf '%s\n' "$test_atoms" | tr -s '[:space:]' '\n')

if [[ ${#test_files[@]} -eq 0 ]]; then
  echo "No Swift test files were selected." >&2
  exit 2
fi

mkdir -p "$junit_dir"

for test_file in "${test_files[@]}"; do
  if [[ ! -f "$test_file" ]]; then
    echo "Discovered test file does not exist: $test_file" >&2
    exit 2
  fi

  class_names="$(perl -ne 'print "$1\n" if /^\s*(?:final\s+)?class\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*XCTestCase\b/' "$test_file")"
  if [[ -z "$class_names" ]]; then
    echo "No XCTestCase class found in $test_file" >&2
    exit 2
  fi

  filter_regex="$(printf '%s\n' "$class_names" | paste -sd '|' -)"
  report_name="$(printf '%s' "$test_file" | tr '/ ' '--').xml"
  report_path="$junit_dir/$report_name"

  swift test --package-path . --parallel --xunit-output "$report_path" --filter "$filter_regex"
  rm -f "${report_path%.xml}-swift-testing.xml"
  sed -i "s#<testcase classname=#<testcase file=\"$test_file\" classname=#g" "$report_path"
done
