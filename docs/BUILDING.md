# Building UTP

Developer build, test and device workflow. Players should use PadMint as described in the
[README](../README.md#release-status).

## Requirements

- an Apple Silicon Mac;
- Xcode and its command-line tools;
- enough local storage for pinned upstream inputs and generated build output;
- a user-owned Unreal Tournament GOTY source for manual import testing; and
- an Apple Development team plus one trusted Developer Mode device for the
  physical path.

All proprietary inputs and generated products stay under ignored `ref/` and
`build/` paths.

## Core developer workflow

```bash
git clone https://github.com/chrissotraidis/utp.git
cd utp

make doctor
make bootstrap
make mac-baseline
make audit-469e
make test
make public-check
```

Useful targets:

| Command | Purpose |
|---|---|
| `make ios-engine-sim-package` | Build the no-audio Simulator diagnostic package |
| `make ios-engine-sim-real-package` | Build the local real-FMOD Simulator experiment |
| `make ios-engine-package` | Build the ad-hoc device diagnostic package |
| `make ios-engine-real-package` | Build the real-FMOD device candidate |
| `make diagnostics` | Collect a redacted local diagnostics archive |
| `make clean-runtime` | Stop project runtimes and shut down Simulators |

Simulator products are development evidence only. The device path requires a
non-secret ten-character team identifier supplied at invocation time:

```bash
DEVELOPMENT_TEAM=YOURTEAMID make device-check
DEVELOPMENT_TEAM=YOURTEAMID make device-run
DEVELOPMENT_TEAM=YOURTEAMID make verify-device
```

`device-run` uses Xcode automatic provisioning, verifies the produced app,
installs it through CoreDevice, and launches the host. Set `DEVICE_UDID` only
when more than one physical iPhone or iPad is connected. Do not commit either
value.

## Repository safety

Run the same fast gate used by pull requests:

```bash
make public-check
```

It rejects tracked or unignored build/reference areas, game packages,
archives, app/IPA products, signing material, likely credentials, local user
paths, oversized files, invalid scripts, malformed third-party metadata,
broken local Markdown links, and prohibited paths in Git history.

Before changing visibility, publishing a source tag, or shipping any binary,
follow [`docs/PUBLIC_RELEASE_CHECKLIST.md`](PUBLIC_RELEASE_CHECKLIST.md).

## Architecture

```mermaid
flowchart LR
    A["Official v469e ARM64 macOS input"] --> B["Deterministic Mach-O and dependency audit"]
    B --> C["Build-time iOS platform preparation"]
    C --> D["Signed native dependencies and narrow shims"]
    D --> E["UIKit host and SDL2 boundary"]
    E --> F["FruCoRe Metal renderer and original engine"]
    G["User-authorized game data"] --> H["Validated transactional import"]
    H --> F
```

The host owns scenes, sandbox paths, onboarding, diagnostics, recovery, and
touch UI. The original engine remains responsible for menus, maps, game rules,
bot behavior, rendering, and the UT network protocol. Imported native code is
not supported.

This is a bounded binary-rehosting experiment, not a browser port, streaming
client, Windows compatibility layer, x86 emulator, or Unreal Engine 1 rewrite.
The exact technical and stop-gate rationale is in
[`docs/UT99_Apple_PRD.md`](UT99_Apple_PRD.md).

## Project map

| Path | Purpose |
|---|---|
| [`Sources/UT99Host/`](../Sources/UT99Host/) | UIKit host, touch UI, import, recovery, and diagnostics |
| [`Sources/UT99Runtime/`](../Sources/UT99Runtime/) | Narrow runtime compatibility shims |
| [`tools/`](../tools/) | Bootstrap, audit, build, package, device, and safety tooling |
| [`Tests/`](../Tests/) | Deterministic shell, Swift, Python, package, and source checks |
| [`third_party/deps.lock.json`](../third_party/deps.lock.json) | Pinned public dependency provenance and licensing intent |
| [`docs/STATUS.md`](STATUS.md) | Current gate, blockers, and verified boundary |
| [`docs/TEST_MATRIX.md`](TEST_MATRIX.md) | Acceptance matrix by environment |
| [`docs/evidence/`](evidence/index.md) | Human-readable evidence ledger; raw artifacts remain local |
| [`docs/PUBLIC_RELEASE_CHECKLIST.md`](PUBLIC_RELEASE_CHECKLIST.md) | Source and binary publication gates |

Generated source trees, upstream binaries, local game data, screenshots/logs
with private context, app bundles, and packaging output stay ignored.
