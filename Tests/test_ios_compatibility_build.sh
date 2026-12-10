#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

bash -n tools/build_ios_dependencies.sh tools/build_ios_frucore_metallib.sh \
  tools/package_local_ipa.sh tools/run_ios_device.sh tools/build_padmint_ios.sh
python3 -m py_compile tools/prepare_ios_engine_artifact.py tools/verify_ios_minimum_versions.py

rg -Fq 'UT99_IOS_MIN ?= 17.0' Makefile
rg -Fq 'ios15-experimental-package:' Makefile
rg -Fq 'UT99_IOS_MIN=15.0 UT99_PACKAGE_MODE=public' Makefile
rg -Fq 'minimum_os="${UT99_IOS_MIN:-17.0}"' tools/build_ios_dependencies.sh
rg -Fq 'minimum_os="${UT99_IOS_MIN:-17.0}"' tools/build_ios_frucore_metallib.sh
rg -Fq 'air_arch="air64_v24"' tools/build_ios_frucore_metallib.sh
rg -Fq 'metal_version_meta='\''!{!"Metal", i32 2, i32 4, i32 0}'\''' tools/build_ios_frucore_metallib.sh
rg -Fq 'air_arch="air64_v25"' tools/build_ios_frucore_metallib.sh
rg -Fq 'metal_version_meta='\''!{!"Metal", i32 3, i32 0, i32 0}'\''' tools/build_ios_frucore_metallib.sh
rg -Fq 'IPHONEOS_DEPLOYMENT_TARGET="$minimum_os"' tools/package_local_ipa.sh
rg -Fq 'minimum_ios_version:$minimum_ios_version' tools/package_local_ipa.sh
rg -Fq 'verify_ios_minimum_versions.py' tools/verify_ios_package.sh
rg -Fq 'if #available(iOS 16.0, *)' Sources/UT99Host/GameViewController.swift
rg -Fq 'UIViewController.attemptRotationToDeviceOrientation()' Sources/UT99Host/GameViewController.swift
rg -Fq 'presentGameDataPicker(contentTypes: [.folder])' Sources/UT99Host/GameViewController.swift

python3 - <<'PY'
from tools.verify_ios_minimum_versions import (
    expected_metal_profile,
    validate_metallib_metadata,
    version_tuple,
)

assert version_tuple("15.0") == (15, 0, 0)
assert version_tuple("15.5.1") == (15, 5, 1)
assert version_tuple("17.0") > version_tuple("15.0")

assert expected_metal_profile((15, 0, 0)).air_arch == "air64_v24"
assert expected_metal_profile((15, 0, 0)).max_metal_version == (2, 4, 0)
assert expected_metal_profile((15, 0, 0)).max_file_version == (1, 2, 6)
assert expected_metal_profile((16, 0, 0)).air_arch == "air64_v25"
assert expected_metal_profile((16, 0, 0)).max_metal_version == (3, 0, 0)
assert expected_metal_profile((17, 0, 0)).air_arch == "air64_v26"
assert expected_metal_profile((17, 0, 0)).max_metal_version == (3, 1, 0)

good_ios15_headers = """
MacOSTarget: 0
FileMajorVersion: 1
FileMinorVersion: 2
FileBugFixVersion: 6
Platform: IOS
PlatformMajor: 15
"""
good_ios15_ir = """
target triple = "air64_v24-apple-ios15.0.0"
!3 = !{i32 2, i32 4, i32 0}
!4 = !{!"Metal", i32 2, i32 4, i32 0}
"""
summary = validate_metallib_metadata(
    headers_output=good_ios15_headers,
    disassembly_output=good_ios15_ir,
    expected=(15, 0, 0),
    is_simulator=False,
)
assert "1.2.6" in summary and "air64_v24-apple-ios15.0.0" in summary

# Regression check: reject the test.1 failure mode (AIR 2.6 / Metal 3.1 / 1.2.7 on iOS 15).
bad_ios15_headers = good_ios15_headers.replace("FileBugFixVersion: 6", "FileBugFixVersion: 7")
bad_ios15_ir = """
target triple = "air64_v26-apple-ios15.0.0"
!3 = !{i32 2, i32 6, i32 0}
!4 = !{!"Metal", i32 3, i32 1, i32 0}
"""
for hdr, ir in ((bad_ios15_headers, good_ios15_ir), (good_ios15_headers, bad_ios15_ir)):
    try:
        validate_metallib_metadata(
            headers_output=hdr,
            disassembly_output=ir,
            expected=(15, 0, 0),
            is_simulator=False,
        )
    except SystemExit:
        pass
    else:
        raise AssertionError("expected iOS 15 metallib validation failure")
PY

echo "iOS compatibility build PASS stableDefault=17.0 experimentalMinimum=15.0"
