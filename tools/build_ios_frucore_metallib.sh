#!/bin/bash
set -euo pipefail

source_metallib="${1:?usage: build_ios_frucore_metallib.sh source.metallib output.metallib [ios|iossim]}"
output_metallib="${2:?usage: build_ios_frucore_metallib.sh source.metallib output.metallib [ios|iossim]}"
platform="${3:-iossim}"
minimum_os="${UT99_IOS_MIN:-17.0}"
[[ "$minimum_os" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || {
  echo "invalid UT99_IOS_MIN: $minimum_os" >&2
  exit 2
}
minimum_triple="$minimum_os"
[[ "$minimum_triple" == *.*.* ]] || minimum_triple="$minimum_triple.0"
minimum_major="${minimum_os%%.*}"

# Match Apple's Metal toolchain ABI for the requested iOS deployment floor:
# iOS 15 requires AIR 2.4 / Metal 2.4 (metallib 1.2.6), iOS 16 uses AIR 2.5 /
# Metal 3.0, and iOS 17+ uses AIR 2.6 / Metal 3.1.
if (( minimum_major < 15 )); then
  echo "unsupported UT99_IOS_MIN for FruCoRe Metal shaders: $minimum_os (minimum supported is 15.0)" >&2
  exit 2
elif (( minimum_major == 15 )); then
  air_arch="air64_v24"
  air_version_meta='!{i32 2, i32 4, i32 0}'
  metal_version_meta='!{!"Metal", i32 2, i32 4, i32 0}'
elif (( minimum_major == 16 )); then
  air_arch="air64_v25"
  air_version_meta='!{i32 2, i32 5, i32 0}'
  metal_version_meta='!{!"Metal", i32 3, i32 0, i32 0}'
else
  air_arch="air64_v26"
  air_version_meta='!{i32 2, i32 6, i32 0}'
  metal_version_meta='!{!"Metal", i32 3, i32 1, i32 0}'
fi

case "$platform" in
  ios) target_triple="${air_arch}-apple-ios${minimum_triple}" ;;
  iossim) target_triple="${air_arch}-apple-ios${minimum_triple}-simulator" ;;
  *) echo "unsupported Metal platform: $platform" >&2; exit 2 ;;
esac

ios_sdk="${UT99_IOS_SDK:-$(xcrun --sdk iphoneos --show-sdk-version)}"
sdk_major="${ios_sdk%%.*}"
sdk_rest="${ios_sdk#*.}"
sdk_minor="${sdk_rest%%.*}"
sdk_version_meta="[2 x i32] [i32 ${sdk_major}, i32 ${sdk_minor}]"

export target_triple air_version_meta metal_version_meta sdk_version_meta

[[ -f "$source_metallib" ]] || { echo "missing source metallib: $source_metallib" >&2; exit 2; }
mkdir -p "$(dirname "$output_metallib")"
work="$(mktemp -d)"
export work
trap 'rm -rf "$work"' EXIT

# Newer Xcode keeps some Metal Toolchain tools beside air-as without exposing
# them to xcrun --find, so look there when xcrun cannot.
metal_tool() {
  xcrun --find "$1" 2>/dev/null && return
  local beside
  beside="$(dirname "$(xcrun --find air-as)")/$1"
  [[ -x "$beside" ]] || { echo "Metal Toolchain tool missing: $1 (run: xcodebuild -downloadComponent MetalToolchain)" >&2; return 1; }
  echo "$beside"
}
objdump="$(metal_tool metal-objdump)"
air_as="$(metal_tool air-as)"
metallib="$(metal_tool metallib)"

# The shipped library retains AIR LLVM IR in its module list. Extract that
# IR, retarget it, and relink it with the current Apple Metal toolchain. The
# old Mac library uses global constructors to copy function-constant values;
# iOS AIR rejects those constructors, so the optional feature flags default
# to false until Frucore supplies the per-pipeline constants.
"$objdump" --metallib --disassemble-symbols=DrawComplexVertex "$source_metallib" > "$work/modules.ll"
awk '/^source_filename/{n++; if (out) close(out); out=sprintf("%s/module-%02d.ll", ENVIRON["work"], n)} /^0x[0-9a-f]+ --/ {if (out) close(out); out=""; next} out{print > out}' "$work/modules.ll"

for module in "$work"/module-*.ll; do
  perl -0777 -pi -e 's/define internal void @_GLOBAL__sub_I_[^\n]+\{.*?\n\}\n\n//s' "$module"
  perl -pi -e 's/^\@llvm\.global_ctors.*$//; s/air64-apple-macosx10\.13\.0/$ENV{"target_triple"}/g; s/!\{i32 2, i32 0, i32 0\}/$ENV{"air_version_meta"}/g; s/!\{!"Metal", i32 2, i32 0, i32 0\}/$ENV{"metal_version_meta"}/g; s/\[2 x i32\] \[i32 26, i32 0\]/$ENV{"sdk_version_meta"}/g; s/addrspace\(2\) global i8 undef/addrspace(2) global i8 0/g' "$module"
  "$air_as" "$module" -o "${module%.ll}.air"
done

"$metallib" "$work"/module-*.air -o "$output_metallib"
headers="$("$objdump" --metallib --all-headers "$output_metallib")"
printf '%s\n' "$headers" | rg -q '^MacOSTarget: 0$'
printf '%s\n' "$headers" | rg -q "^PlatformMajor: ${minimum_major}$"
if (( minimum_major == 15 )); then
  printf '%s\n' "$headers" | rg -q '^FileMajorVersion: 1$'
  printf '%s\n' "$headers" | rg -q '^FileMinorVersion: 2$'
  printf '%s\n' "$headers" | rg -q '^FileBugFixVersion: 6$'
fi
