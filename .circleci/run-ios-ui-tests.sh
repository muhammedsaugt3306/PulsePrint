#!/usr/bin/env bash
# Run discovered XCUITest classes on one iPhone Simulator and emit JUnit XML.

set -euo pipefail

test_atoms="${1:?Pass the discovered XCUITest files}"
junit_path="${2:?Pass the JUnit output file}"

test_files=()
while IFS= read -r test_file; do
  [[ -n "$test_file" ]] && test_files+=("$test_file")
done < <(printf '%s\n' "$test_atoms" | tr -s '[:space:]' '\n')

if [[ ${#test_files[@]} -eq 0 ]]; then
  echo "No XCUITest source files were selected." >&2
  exit 2
fi
echo "Selected XCUITest source files: ${test_files[*]}"

simulator_id="$(xcrun simctl list devices available | awk -F '[()]' '/iPhone/ {print $2; exit}')"
if [[ -z "$simulator_id" ]]; then
  echo "No available iPhone simulator was found." >&2
  exit 2
fi
echo "Selected iPhone Simulator ID: $simulator_id"

test_selection=()
for test_file in "${test_files[@]}"; do
  if [[ ! -f "$test_file" ]]; then
    echo "Discovered test file does not exist: $test_file" >&2
    exit 2
  fi
  test_class="$(basename "$test_file" .swift)"
  test_selection+=("-only-testing:LoopLabAppUITests/$test_class")
done

result_bundle="/tmp/LoopLab-HomeUITests.xcresult"
json_report="/tmp/LoopLab-HomeUITests-tests.json"
rm -rf "$result_bundle" "$json_report" "$junit_path"
mkdir -p "$(dirname "$junit_path")"

echo "Starting Xcode UI tests for arm64 iOS Simulator."
set +e
xcodebuild test \
  -project LoopLab.xcodeproj \
  -scheme LoopLab \
  -destination "platform=iOS Simulator,id=$simulator_id,arch=arm64" \
  "${test_selection[@]}" \
  -parallel-testing-enabled NO \
  -resultBundlePath "$result_bundle" \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=YES \
  CODE_SIGNING_ALLOWED=NO
test_exit=$?
set -e
echo "xcodebuild test finished with exit code $test_exit."

if [[ -d "$result_bundle" ]]; then
  echo "Exporting XCTest result bundle to JUnit XML: $junit_path"
  xcrun xcresulttool get test-results tests --format json --path "$result_bundle" > "$json_report"
  python3 .circleci/xcresult-to-junit.py "$json_report" "$junit_path" "${test_files[@]}"
  echo "JUnit report written to $junit_path"
else
  echo "Xcode did not produce a result bundle." >&2
  exit "$test_exit"
fi

if [[ "$test_exit" -ne 0 ]]; then
  exit "$test_exit"
fi
