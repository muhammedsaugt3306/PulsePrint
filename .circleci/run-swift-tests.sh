#!/usr/bin/env bash
# CircleCI Smarter Testing adapter for SwiftPM XCTest source files.
# SwiftPM JUnit output lacks a testcase file attribute; this adds it for test splitting.

set -euo pipefail

test_atoms="${1:?Pass the discovered Swift test files}"
junit_path="${2:?Pass the JUnit output file}"

test_files=()
while IFS= read -r test_file; do
  [[ -n "$test_file" ]] && test_files+=("$test_file")
done < <(printf '%s\n' "$test_atoms" | tr -s '[:space:]' '\n')

if [[ ${#test_files[@]} -eq 0 ]]; then
  echo "No Swift test files were selected." >&2
  exit 2
fi

class_names=()
class_files=()
for test_file in "${test_files[@]}"; do
  if [[ ! -f "$test_file" ]]; then
    echo "Discovered test file does not exist: $test_file" >&2
    exit 2
  fi

  while IFS= read -r class_name; do
    [[ -n "$class_name" ]] || continue
    class_names+=("$class_name")
    class_files+=("$test_file")
  done < <(perl -ne 'print "$1\n" if /^\s*(?:final\s+)?class\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*XCTestCase\b/' "$test_file")
done

if [[ ${#class_names[@]} -eq 0 ]]; then
  echo "No XCTestCase classes were found in discovered test files." >&2
  exit 2
fi

filter_regex="$(printf '%s\n' "${class_names[@]}" | paste -sd '|' -)"
mkdir -p "$(dirname "$junit_path")"

swift test --package-path . --parallel --xunit-output "$junit_path" --filter "$filter_regex"
rm -f "${junit_path%.xml}-swift-testing.xml"

for index in "${!class_names[@]}"; do
  class_name="${class_names[$index]}"
  test_file="${class_files[$index]}"
  sed -i "s#<testcase classname=\"\\([^\"]*${class_name}\\)\"#<testcase file=\"${test_file}\" classname=\"\\1\"#g" "$junit_path"
done
