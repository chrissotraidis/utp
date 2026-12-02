# UTP

<p align="center">
  <img src="Sources/UT99Host/Assets.xcassets/AppIcon.appiconset/UTP-AppIcon-1024.png" width="128" height="128" alt="UTP app icon">
</p>

<p align="center">
  <img alt="iOS and iPadOS 17+" src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-17%2B-0A84FF?logo=apple">
  <img alt="FruCoRe Metal renderer" src="https://img.shields.io/badge/renderer-FruCoRe%20Metal-5E5CE6">
  <img alt="Original v469e engine rehosted" src="https://img.shields.io/badge/game%20code-original%20v469e%20engine%2C%20rehosted-FF9F0A">
  <img alt="Developer preview" src="https://img.shields.io/badge/status-developer%20preview-FFD60A">
  <img alt="Game data not included" src="https://img.shields.io/badge/game%20data-not%20included-FF453A">
  <a href="https://github.com/chrissotraidis/padmint"><img alt="Build UTP with PadMint" src="https://img.shields.io/badge/PadMint-build%20your%20own-3EB489"></a>
  <a href="https://discord.gg/xwHfUD2bxW"><img alt="Join the UTP Discord" src="https://img.shields.io/badge/Discord-Join%20the%20community-5865F2?logo=discord&amp;logoColor=white"></a>
</p>

**Unreal Tournament 99 on iPhone and iPad, running the original OldUnreal v469e engine inside a native iOS app.**
UTP brings Metal rendering, touch controls, controller, keyboard and mouse support,
game-file setup and classic online play to the original game. It is a native host
for the real engine, so there is no streaming, emulation or remake involved.

UTP hosts the official
[OldUnreal v469e](https://github.com/OldUnreal/UnrealTournamentPatches/releases/tag/v469e)
ARM64 runtime. The original game still owns its menus, maps, bots, weapons, rules
and multiplayer protocol. UTP supplies the Apple-platform layer around it: Metal
presentation, touch input, lifecycle, game-file setup, recovery and diagnostics.
It builds on SDL2, FruCoRe/OpenGLDrv, OpenAL Soft, mpg123, libsndfile, libxmp and
their contributors.

> [!NOTE]
> **AI disclosure:** UTP uses substantial AI assistance for code, tests,
> documentation, debugging and maintenance. Some support replies and maintenance
> tasks are automated. There is no audited percentage of AI-generated code.
> Build, test and device records describe what was checked. This disclosure
> concerns UTP's workflow, not the authorship of its upstream projects.

<a id="release-status"></a>
## Get UTP

There is no prebuilt app. Each release publishes the recipe
[PadMint](https://github.com/chrissotraidis/padmint) follows to build your own copy.

**On an Apple Silicon Mac:** open [PadMint](https://github.com/chrissotraidis/padmint/releases/latest)
0.5.5 or newer with Xcode installed, choose **Unreal Tournament** and follow the page.
PadMint builds UTP from this repository's
[latest release](https://github.com/chrissotraidis/utp/releases/latest) and saves an
app file for your iPhone or iPad. Install it with your own Apple ID.

**No Mac?** Build it on GitHub's free Mac from Windows, Linux or any computer with a
web browser by following
[PadMint's steps](https://github.com/chrissotraidis/padmint#no-mac-build-on-githubs-mac).

UTP needs iOS or iPadOS 17 or later and runs on normally signed, stock devices
without a jailbreak, JIT or downloaded executable code. To update, install the new
copy over the old one with the same tool and Apple ID, and your saves stay.

### Getting the game files

The app contains no Epic game data. On first launch, choose one of two ways in:

1. **Get Game Data** explains the source, approximate size, terms and destination
   before you agree. It downloads the original GOTY disc image through the
   [OldUnreal full-game installer](https://www.oldunreal.com/downloads/unrealtournament/full-game-installers/)
   route, verifies it by size and SHA-256, extracts only supported data, installs it
   transactionally and removes the temporary image.
2. **Import Files** accepts a folder or ZIP of a GOTY installation you already have.
   It rejects unsafe paths, encrypted entries and desktop executables.

UTP keeps only the `Maps`, `Music`, `Sounds` and `Textures` data in its private app
container and never runs native code from imported content. Epic's terms and
OldUnreal's current instructions still apply. See the
[player guide](docs/PLAYER_GUIDE.md#getting-the-game-files) and
[data compatibility](docs/DATA_COMPATIBILITY.md).

## Current status

UTP 0.1.4 is the current release. It makes the game come up the right way up and
fill the screen when iPadOS shows UTP on a TV or monitor. It was tested on an iPad
Pro connected to a 1280×720 TV with a controller: installed over the previous build
with saves kept, opened from PadMint and played.

UTP builds, installs and runs the full game on physical iPhone and iPad with touch
gameplay and audio. Xbox controller startup and hot-connect, hardware and virtual
keyboard text, Gameplay-mode WASD, captured mouse/trackpad look and simultaneous
controller plus keyboard/pointer play were accepted on physical hardware. The
original v469 server browser has joined real community servers. There is no
TestFlight or App Store build.

Known limitations:

- Original UWindow menu text stays small at the engine's maximum GUI scale.
- Some projectile, shadow or alpha effects can render as large black polygons.
- On a TV, the trackpad pointer and the game's menu cursor don't line up, and play
  is a little less smooth than on the iPad's own screen.
- Physical-device server browsing, audio-route interruptions, long sessions and
  wider device coverage need more testing.

See [known issues](docs/KNOWN_ISSUES.md), [status](docs/STATUS.md), the
[test matrix](docs/TEST_MATRIX.md) and the [evidence ledger](docs/evidence/index.md).

## Frequently asked questions

<details>
<summary><strong>Is Unreal Tournament 99 free, and where do I get the files?</strong></summary>

For practical purposes, the game is currently available online at no cost through
OldUnreal's [full-game installers](https://www.oldunreal.com/downloads/unrealtournament/full-game-installers/).
They download the original GOTY disc image and apply the latest OldUnreal patch.
UTP uses that established source path. Your build omits the GOTY disc image and the
game data supplied during setup, but includes a transformed engine runtime. Free
access to the game is separate from permission to redistribute that runtime.
Epic's terms still apply.

</details>

<details>
<summary><strong>Which devices are supported?</strong></summary>

Arm64 iPhone and iPad on iOS/iPadOS 17 or later. UTP has been tested extensively on
physical devices in both families. Model-specific and peripheral issues are tracked
in [known issues](docs/KNOWN_ISSUES.md).

</details>

<details>
<summary><strong>How do the controls work?</strong></summary>

The left thumb has the movement stick plus SCORE, USE, PREV and NEXT. The right thumb
has the look stick, FIRE, ALT, JUMP and DUCK. The **•••** button opens UTP's settings
and MENU opens the original Unreal interface. Opacity, scale, handedness, layout and
saved profiles are adjustable. Gameplay WASD and pointer look need **Gameplay
Controls** mode. Gyro aiming is not included. See the
[control guide](docs/PLAYER_GUIDE.md#controls-and-input).

</details>

<details>
<summary><strong>Does UTP connect to real Unreal Tournament servers?</strong></summary>

Yes. UTP uses the original v469e server browser and protocol, and the current build
has joined real community servers through the original menu, downloaded data-only
packages, survived a map transition and disconnected cleanly. Device edge cases and
observer-confirmed chat are tracked in
[network compatibility](docs/NETWORK_COMPATIBILITY.md).

</details>

<details>
<summary><strong>Will updates preserve imported data?</strong></summary>

The importer uses a transactional install boundary, rollback tests pass, and physical
builds have been updated in place repeatedly. Keep backing up imported data while
UTP is pre-release.

</details>

<details>
<summary><strong>Is UTP open source?</strong></summary>

Not currently in the broad licensing sense. The project-owned source is public for
inspection, but no top-level reuse license has been granted. Third-party components
retain their own terms. See [RIGHTS_AND_LICENSES.md](RIGHTS_AND_LICENSES.md).

</details>

## Report a problem

In UTP, open the **•••** panel and choose **Report a Problem**, which opens the UTP
issue page. Read [SUPPORT.md](SUPPORT.md), then use the structured
[bug report](https://github.com/chrissotraidis/utp/issues/new/choose) with the
release or commit, device and OS version, and exact reproduction steps. Use
[SECURITY.md](SECURITY.md) for sensitive reports.

Share only redacted diagnostics. Never share game data, generated runtime images,
signing files, credentials or private paths.

## Build and contribute

Development uses an Apple Silicon Mac with Xcode. All proprietary inputs and
generated products stay under ignored `ref/` and `build/` paths.

```bash
make doctor
make bootstrap
make test
make public-check
```

Pull requests should be focused, run `make public-check`, state the validation
performed and keep Simulator evidence apart from physical-device acceptance.

[Build instructions](docs/BUILDING.md) · [Contribution guidelines](CONTRIBUTING.md) ·
[Architecture and project map](docs/BUILDING.md#architecture) ·
[Public release checklist](docs/PUBLIC_RELEASE_CHECKLIST.md)

## Community and support

[Join the Discord](https://discord.gg/xwHfUD2bxW) for help and news. It is one
community for UTP and its sibling projects, such as KartPad, BlueWake and
MeleePad. Ask about setup and installing, share how it runs on your device, and
hear about new releases first.

Found a bug? [Open an issue](https://github.com/chrissotraidis/utp/issues) with
your device, its OS version and the steps that led to it.

## License

UTP's own code is released under the [MIT License](LICENSE). That license does not
relicense OldUnreal v469e, SDL2, FruCoRe/OpenGLDrv, OpenAL Soft, mpg123,
libsndfile, libxmp, Epic game data, or the official runtime. Each keeps its own
terms. See [RIGHTS_AND_LICENSES.md](RIGHTS_AND_LICENSES.md).

## Legal

UTP is an independent, unofficial preservation and engineering project.
It is not affiliated with or endorsed by Epic Games, OldUnreal, or Apple.
Unreal Tournament, Unreal, OldUnreal, Apple platform names, and all other
third-party names and trademarks belong to their respective owners.
