#!/usr/bin/env python3
"""Reject an iOS app whose embedded runtime or shaders exceed its declared minimum OS."""

from __future__ import annotations

import argparse
import os
import plistlib
import re
import subprocess
from dataclasses import dataclass
from pathlib import Path


VERSION_RE = re.compile(r"^\s*(?:minos|version)\s+(\d+(?:\.\d+){1,2})\s*$", re.MULTILINE)
TRIPLE_RE = re.compile(r'target triple = "([^"]+)"')
AIR_VERSION_RE = re.compile(r"!\{i32 (\d+), i32 (\d+), i32 (\d+)\}")
METAL_VERSION_RE = re.compile(r'!\{!"Metal", i32 (\d+), i32 (\d+), i32 (\d+)\}')


@dataclass(frozen=True)
class MetalProfile:
    air_arch: str
    max_air_version: tuple[int, int, int]
    max_metal_version: tuple[int, int, int]
    max_file_version: tuple[int, int, int]


def version_tuple(value: str) -> tuple[int, int, int]:
    parts = [int(part) for part in value.split(".")]
    if len(parts) not in (2, 3):
        raise ValueError(f"invalid version: {value}")
    return tuple((parts + [0, 0])[:3])


def version_string(value: tuple[int, int, int]) -> str:
    return ".".join(str(part) for part in value)


def expected_metal_profile(minimum_os: tuple[int, int, int]) -> MetalProfile:
    major = minimum_os[0]
    if major < 15:
        raise ValueError(f"unsupported iOS minimum version for Metal shaders: {version_string(minimum_os)}")
    if major == 15:
        return MetalProfile(
            air_arch="air64_v24",
            max_air_version=(2, 4, 0),
            max_metal_version=(2, 4, 0),
            max_file_version=(1, 2, 6),
        )
    if major == 16:
        return MetalProfile(
            air_arch="air64_v25",
            max_air_version=(2, 5, 0),
            max_metal_version=(3, 0, 0),
            max_file_version=(1, 2, 7),
        )
    return MetalProfile(
        air_arch="air64_v26",
        max_air_version=(2, 6, 0),
        max_metal_version=(3, 1, 0),
        max_file_version=(1, 2, 7),
    )


def find_metal_objdump() -> str:
    found = subprocess.run(
        ["xcrun", "--find", "metal-objdump"],
        capture_output=True,
        text=True,
    )
    if found.returncode == 0 and found.stdout.strip():
        return found.stdout.strip()
    air_as = subprocess.run(
        ["xcrun", "--find", "air-as"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()
    candidate = Path(air_as).parent / "metal-objdump"
    if not candidate.is_file() or not os.access(candidate, os.X_OK):
        raise SystemExit(
            f"minimum-version audit failed: metal-objdump not found beside {air_as}"
        )
    return str(candidate)


def parse_metallib_headers(output: str) -> dict[str, str]:
    headers: dict[str, str] = {}
    for line in output.splitlines():
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        key = key.strip()
        if key in {
            "MacOSTarget",
            "FileMajorVersion",
            "FileMinorVersion",
            "FileBugFixVersion",
            "Platform",
            "PlatformMajor",
        }:
            headers[key] = value.strip()
    return headers


def validate_metallib_metadata(
    *,
    headers_output: str,
    disassembly_output: str,
    expected: tuple[int, int, int],
    is_simulator: bool,
) -> str:
    profile = expected_metal_profile(expected)
    headers = parse_metallib_headers(headers_output)
    if headers.get("MacOSTarget") != "0":
        raise SystemExit(
            f"minimum-version audit failed: default.metallib MacOSTarget={headers.get('MacOSTarget')!r}"
        )

    expected_platform = "IOS (SIMULATOR)" if is_simulator else "IOS"
    if headers.get("Platform") != expected_platform:
        raise SystemExit(
            f"minimum-version audit failed: default.metallib Platform={headers.get('Platform')!r}, "
            f"expected {expected_platform!r}"
        )

    platform_major = int(headers.get("PlatformMajor", "-1"))
    if platform_major != expected[0]:
        raise SystemExit(
            f"minimum-version audit failed: default.metallib PlatformMajor={platform_major}, "
            f"expected {expected[0]}"
        )

    file_version = (
        int(headers.get("FileMajorVersion", "-1")),
        int(headers.get("FileMinorVersion", "-1")),
        int(headers.get("FileBugFixVersion", "-1")),
    )
    if file_version > profile.max_file_version:
        raise SystemExit(
            f"minimum-version audit failed: default.metallib format {version_string(file_version)} "
            f"exceeds {version_string(profile.max_file_version)} for iOS {version_string(expected)}"
        )

    expected_triple = f"{profile.air_arch}-apple-ios{version_string(expected)}"
    if is_simulator:
        expected_triple += "-simulator"
    triples = TRIPLE_RE.findall(disassembly_output)
    if not triples:
        raise SystemExit("minimum-version audit failed: default.metallib disassembly has no target triple")
    for triple in triples:
        if triple != expected_triple:
            raise SystemExit(
                f"minimum-version audit failed: default.metallib target triple {triple!r}, "
                f"expected {expected_triple!r}"
            )

    metal_versions = [tuple(int(part) for part in m) for m in METAL_VERSION_RE.findall(disassembly_output)]
    if not metal_versions:
        raise SystemExit("minimum-version audit failed: default.metallib missing Metal language_version metadata")
    for metal_ver in metal_versions:
        if metal_ver > profile.max_metal_version:
            raise SystemExit(
                f"minimum-version audit failed: default.metallib Metal {version_string(metal_ver)} "
                f"exceeds {version_string(profile.max_metal_version)} for iOS {version_string(expected)}"
            )

    air_versions = [tuple(int(part) for part in m) for m in AIR_VERSION_RE.findall(disassembly_output)]
    if not air_versions:
        raise SystemExit("minimum-version audit failed: default.metallib missing AIR version metadata")
    for air_ver in air_versions:
        if air_ver > profile.max_air_version:
            raise SystemExit(
                f"minimum-version audit failed: default.metallib AIR {version_string(air_ver)} "
                f"exceeds {version_string(profile.max_air_version)} for iOS {version_string(expected)}"
            )

    return (
        f"metallib={version_string(file_version)}"
        f"({expected_triple},air={version_string(max(air_versions))},metal={version_string(max(metal_versions))})"
    )


def macho_minimum(path: Path) -> tuple[tuple[int, int, int], bool]:
    output = subprocess.run(
        ["xcrun", "vtool", "-show-build", str(path)],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    is_simulator = "platform IOSSIMULATOR" in output
    is_device = bool(re.search(r"platform IOS(\s|$)", output)) or "LC_VERSION_MIN_IPHONEOS" in output
    if not is_device and not is_simulator:
        raise SystemExit(f"minimum-version audit failed: not an iOS image: {path.name}")
    match = VERSION_RE.search(output)
    if not match:
        raise SystemExit(f"minimum-version audit failed: no minimum OS: {path.name}")
    return version_tuple(match.group(1)), is_simulator


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--app", type=Path, required=True)
    parser.add_argument("--expected", required=True)
    args = parser.parse_args()

    expected = version_tuple(args.expected)
    info_path = args.app / "Info.plist"
    executable = args.app / "UT99Apple"
    frameworks = args.app / "Frameworks"
    engine = frameworks / "UnrealTournament.dylib"
    metallib = args.app / "default.metallib"
    for required in (info_path, executable, engine, metallib):
        if not required.is_file():
            raise SystemExit(f"minimum-version audit failed: missing {required}")

    with info_path.open("rb") as handle:
        declared = plistlib.load(handle).get("MinimumOSVersion")
    if declared is None or version_tuple(str(declared)) != expected:
        raise SystemExit(
            f"minimum-version audit failed: Info.plist declares {declared!r}, "
            f"expected {args.expected}"
        )

    audited = [executable, *sorted(frameworks.glob("*.dylib"))]
    versions: dict[str, tuple[int, int, int]] = {}
    platforms: set[bool] = set()
    for image in audited:
        minimum, is_sim = macho_minimum(image)
        versions[image.name] = minimum
        platforms.add(is_sim)
        if minimum > expected:
            raise SystemExit(
                f"minimum-version audit failed: {image.name} requires "
                f"{version_string(minimum)}, expected at most {args.expected}"
            )

    if len(platforms) != 1:
        raise SystemExit("minimum-version audit failed: mixed iOS device and simulator images in bundle")
    is_simulator = next(iter(platforms))

    for exact in (executable.name, engine.name):
        if versions[exact] != expected:
            raise SystemExit(
                f"minimum-version audit failed: {exact} declares "
                f"{version_string(versions[exact])}, expected exactly {args.expected}"
            )

    objdump = find_metal_objdump()
    headers_output = subprocess.run(
        [objdump, "--metallib", "--all-headers", str(metallib)],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    disassembly_output = subprocess.run(
        [objdump, "--metallib", "--disassemble-symbols=DrawComplexVertex", str(metallib)],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    metallib_summary = validate_metallib_metadata(
        headers_output=headers_output,
        disassembly_output=disassembly_output,
        expected=expected,
        is_simulator=is_simulator,
    )

    detail = ", ".join(
        f"{name}={version_string(minimum)}" for name, minimum in sorted(versions.items())
    )
    print(f"minimum_version_audit=passed expected={args.expected} {metallib_summary} {detail}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
