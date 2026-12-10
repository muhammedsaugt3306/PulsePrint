#!/usr/bin/env python3
"""Convert xcresulttool test-node JSON into file-attributed JUnit XML."""

from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any


def duration_seconds(value: Any) -> float:
    if isinstance(value, (int, float)):
        return max(float(value), 0.0)
    if isinstance(value, str):
        match = re.search(r"([0-9]+(?:\.[0-9]+)?)", value)
        if match:
            return float(match.group(1))
    return 0.0


def test_cases(node: Any) -> list[dict[str, Any]]:
    found: list[dict[str, Any]] = []
    if isinstance(node, dict):
        if node.get("nodeType") == "Test Case":
            found.append(node)
        else:
            for child in node.get("children", []):
                found.extend(test_cases(child))
    elif isinstance(node, list):
        for child in node:
            found.extend(test_cases(child))
    return found


def failure_message(node: dict[str, Any]) -> str:
    messages = [
        child.get("name", "Test failed")
        for child in node.get("children", [])
        if child.get("nodeType") == "Failure Message"
    ]
    return "\n".join(messages) or "Xcode reported a test failure."


def source_for(identifier: str, source_files: list[Path]) -> Path:
    matches = [source for source in source_files if source.stem in identifier]
    if len(matches) == 1:
        return matches[0]
    if len(source_files) == 1:
        return source_files[0]
    raise ValueError(f"Could not map XCTest case {identifier!r} to a source file")


def main() -> int:
    if len(sys.argv) < 4:
        print(
            "Usage: xcresult-to-junit.py TESTS.json OUTPUT.xml SOURCE.swift [SOURCE.swift ...]",
            file=sys.stderr,
        )
        return 2

    json_path = Path(sys.argv[1])
    output_file = Path(sys.argv[2])
    source_files = [Path(value) for value in sys.argv[3:]]

    with json_path.open(encoding="utf-8") as handle:
        payload = json.load(handle)

    cases = test_cases(payload.get("testNodes", []))
    if not cases:
        print(f"No XCTest cases found in {json_path}", file=sys.stderr)
        return 1

    suite_name = "LoopLabAppUITests"
    failures = 0
    skipped = 0
    total_time = 0.0
    suite = ET.Element("testsuite", {"name": suite_name})

    for case in cases:
        identifier = case.get("nodeIdentifier", case.get("name", "Unknown test"))
        name = case.get("name", identifier)
        source_file = source_for(identifier, source_files)
        duration = duration_seconds(case.get("duration"))
        total_time += duration

        components = identifier.split("/")
        class_name = components[-2] if len(components) > 1 else suite_name
        test_case = ET.SubElement(
            suite,
            "testcase",
            {
                "classname": f"{suite_name}.{class_name}",
                "name": name,
                "file": str(source_file),
                "time": f"{duration:.3f}",
            },
        )

        result = case.get("result", "unknown")
        if result == "Skipped":
            skipped += 1
            ET.SubElement(test_case, "skipped", {"message": "Skipped by XCTest"})
        elif result not in ("Passed", "Expected Failure"):
            failures += 1
            failure = ET.SubElement(
                test_case,
                "failure",
                {"message": failure_message(case), "type": result},
            )
            failure.text = identifier

    suite.set("tests", str(len(cases)))
    suite.set("failures", str(failures))
    suite.set("errors", "0")
    suite.set("skipped", str(skipped))
    suite.set("time", f"{total_time:.3f}")

    output_file.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(suite, space="  ")
    ET.ElementTree(suite).write(output_file, encoding="utf-8", xml_declaration=True)
    print(f"Wrote {len(cases)} JUnit test cases to {output_file}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
