#!/usr/bin/env bash
# Run each discovered XCUITest source file and emit file-attributed JUnit XML.

set -euo pipefail

test_atoms="${1:?Pass the discovered XCUITest files}"
junit_dir="${2:?Pass the JUnit output directory}"

test_files=()
while IFS= read -r test_file; do
  [[ -n "$test_file" ]] && test_files+=("$test_file")
done < <(printf '%s\n' "$test_atoms" | tr -s '[:space:]' '\n')

if [[ ${#test_files[@]} -eq 0 ]]; then
  echo "No XCUITest source files were selected." >&2
  exit 2
fi

simulator_id="$(xcrun simctl list devices available | awk -F '[()]' '/iPhone/ {print $2; exit}')"
if [[ -z "$simulator_id" ]]; then
  echo "No available iPhone simulator was found." >&2
  exit 2
fi

mkdir -p "$junit_dir"

for test_file in "${test_files[@]}"; do
  if [[ ! -f "$test_file" ]]; then
    echo "Discovered test file does not exist: $test_file" >&2
    exit 2
  fi

  test_class="$(basename "$test_file" .swift)"
  result_bundle="/tmp/LoopLab-$test_class.xcresult"
  json_report="/tmp/LoopLab-$test_class-tests.json"
  junit_report="$junit_dir/$test_class.xml"

  rm -rf "$result_bundle" "$json_report" "$junit_report"

  set +e
  xcodebuild test \
    -project LoopLab.xcodeproj \
    -scheme LoopLab \
    -destination "platform=iOS Simulator,id=$simulator_id" \
    -only-testing:"LoopLabAppUITests/$test_class" \
    -parallel-testing-enabled NO \
    -resultBundlePath "$result_bundle" \
    CODE_SIGNING_ALLOWED=NO
  test_exit=$?
  set -e

  if [[ -d "$result_bundle" ]]; then
    xcrun xcresulttool get test-results tests --format json --path "$result_bundle" > "$json_report"
    python3 .circleci/xcresult-to-junit.py "$json_report" "$test_file" "$junit_report"
  else
    echo "Xcode did not produce a result bundle for $test_class." >&2
    exit "$test_exit"
  fi

  if [[ "$test_exit" -ne 0 ]]; then
    exit "$test_exit"
  fi
done
