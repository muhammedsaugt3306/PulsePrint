#!/usr/bin/env python3
"""Provision an unsigned Loop Lab IPA with a SmartSpectra credential locally.

The credential is read from SMARTSPECTRA_API_KEY or a hidden terminal prompt.
It is never printed. The source IPA is copied entry-for-entry so ZIP metadata,
including executable mode bits, is preserved while only the app Info.plist is
rewritten.
"""

from __future__ import annotations

import argparse
import getpass
import hashlib
import os
import plistlib
import shutil
import sys
import tempfile
import zipfile
from pathlib import Path, PurePosixPath

PLIST_SUFFIX = "/Info.plist"
APP_PREFIX = "Payload/"
KEY_NAME = "LoopLabSmartSpectraAPIKey"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def find_app_plist(entries: list[zipfile.ZipInfo]) -> zipfile.ZipInfo:
    matches = []
    for entry in entries:
        parts = PurePosixPath(entry.filename).parts
        if (
            len(parts) == 3
            and parts[0] == "Payload"
            and parts[1].endswith(".app")
            and parts[2] == "Info.plist"
        ):
            matches.append(entry)
    if len(matches) != 1:
        raise RuntimeError(
            f"Expected exactly one Payload/*.app/Info.plist, found {len(matches)}."
        )
    return matches[0]


def read_credential() -> str:
    value = os.environ.get("SMARTSPECTRA_API_KEY", "").strip()
    if not value:
        value = getpass.getpass("SmartSpectra API key (hidden): ").strip()
    if not value:
        raise RuntimeError("SmartSpectra API key is empty.")
    if "\n" in value or "\r" in value:
        raise RuntimeError("SmartSpectra API key must be a single line.")
    return value


def default_output(source: Path) -> Path:
    stem = source.name[:-4] if source.name.lower().endswith(".ipa") else source.name
    return source.with_name(f"{stem}-SmartSpectra-local.ipa")


def provision(source: Path, output: Path, credential: str, replace: bool) -> None:
    if not source.is_file():
        raise RuntimeError(f"Input IPA does not exist: {source}")
    if source.resolve() == output.resolve():
        raise RuntimeError("Output must be a different file from the source IPA.")
    if output.exists() and not replace:
        raise RuntimeError(f"Output already exists: {output}. Use --replace to overwrite.")

    output.parent.mkdir(parents=True, exist_ok=True)
    temp_path: Path | None = None

    try:
        with zipfile.ZipFile(source, "r") as src:
            entries = src.infolist()
            plist_entry = find_app_plist(entries)
            plist_data = src.read(plist_entry)
            plist = plistlib.loads(plist_data)

            existing = str(plist.get(KEY_NAME, "") or "").strip()
            if existing and not replace:
                raise RuntimeError(
                    "Input IPA already contains a SmartSpectra credential. "
                    "Use --replace only if you intentionally want to replace it."
                )

            plist[KEY_NAME] = credential
            updated_plist = plistlib.dumps(
                plist,
                fmt=plistlib.FMT_BINARY,
                sort_keys=False,
            )

            fd, temp_name = tempfile.mkstemp(
                prefix=f".{output.name}.",
                suffix=".tmp",
                dir=output.parent,
            )
            os.close(fd)
            temp_path = Path(temp_name)

            with zipfile.ZipFile(temp_path, "w", allowZip64=True) as dst:
                dst.comment = src.comment
                for entry in entries:
                    payload = updated_plist if entry.filename == plist_entry.filename else src.read(entry)
                    dst.writestr(entry, payload)

        with zipfile.ZipFile(temp_path, "r") as check:
            check.testzip()
            check_plist_entry = find_app_plist(check.infolist())
            check_plist = plistlib.loads(check.read(check_plist_entry))
            if not str(check_plist.get(KEY_NAME, "") or "").strip():
                raise RuntimeError("Credential verification failed after IPA rewrite.")

        shutil.move(str(temp_path), str(output))
        temp_path = None
    finally:
        if temp_path is not None and temp_path.exists():
            temp_path.unlink(missing_ok=True)


def main() -> int:
    parser = argparse.ArgumentParser(
        description=(
            "Inject LoopLabSmartSpectraAPIKey into an unsigned Loop Lab IPA locally "
            "without printing the credential."
        )
    )
    parser.add_argument("ipa", type=Path, help="Unsigned Loop Lab IPA")
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        help="Output IPA path (default: <input>-SmartSpectra-local.ipa)",
    )
    parser.add_argument(
        "--replace",
        action="store_true",
        help="Allow replacing an existing output or credential.",
    )
    args = parser.parse_args()

    source = args.ipa.expanduser()
    output = (args.output or default_output(source)).expanduser()

    try:
        credential = read_credential()
        provision(source, output, credential, args.replace)
    except (RuntimeError, zipfile.BadZipFile, plistlib.InvalidFileException, OSError) as exc:
        print(f"Provisioning failed: {exc}", file=sys.stderr)
        return 1

    print(f"Provisioned IPA: {output}")
    print(f"SHA-256: {sha256_file(output)}")
    print("SmartSpectra credential: embedded locally (value not displayed)")
    print("Next: re-sign/install this output IPA with Sideloadly or your normal iOS sideload tool.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
