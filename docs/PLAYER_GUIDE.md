# UTP player guide

Game files, controls, online play and what has been tested. The
[README](../README.md) has the short version.

![Unreal Tournament 99 gameplay in UTP with the Flak Cannon visible](readme/utp-gameplay-flak-cannon.png)

<p align="center"><em>Current UTP gameplay build, tested extensively on physical iPhone and iPad.</em></p>

## Getting the game files

UTP and Unreal Tournament are deliberately separate. The repository and app
package contain no Epic game data, disc image, or prepared game installation.

### Where do the files come from?

- **Official OldUnreal route:** the
  [OldUnreal full-game installer page](https://www.oldunreal.com/downloads/unrealtournament/full-game-installers/)
  is the recommended source of truth. OldUnreal currently makes the full game
  available online through free-to-download installers. Those installers
  download the original Unreal Tournament 99 GOTY disc image from OldUnreal's
  file servers, use Archive.org only as a fallback, and apply the latest
  OldUnreal patch.
- **An existing copy:** if you already have a user-authorized GOTY installation,
  UTP can import its supported data from a folder or ZIP.

In practical terms, this means you can obtain the game data online through the
established OldUnreal route without buying a separate copy from UTP. UTP is
simply using that path: it does not mirror, sell, or relicense the game. Epic's
terms and OldUnreal's current instructions still apply.

### How does setup work inside UTP?

The current UTP build presents two choices on first launch:

1. **Get Game Data** explains the source, approximate size, terms, and
   destination before consent. It verifies the exact installer image by size
   and SHA-256, extracts only supported data, installs it transactionally, and
   removes the temporary image.
2. **Import Files** accepts a folder or ZIP you already have. It rejects unsafe
   paths, encrypted entries, and desktop/native executables before replacing a
   working installation.

UTP keeps only the supported `Maps`, `Music`, `Sounds`, and `Textures` data in
its app container. It does not import the desktop `System` directory or run
native code from imported content. This describes implemented behavior, not
a finding that distribution rights have been cleared. Public previews already
exist; the earlier written-permission gate remains unresolved in the public
record. Review the applicable terms and any separate permission for the shipped
runtime and acquisition flow; Apple review requirements depend on the selected
channel. See
[`docs/DATA_COMPATIBILITY.md`](DATA_COMPATIBILITY.md) and
[`docs/DISTRIBUTION_AND_ONBOARDING.md`](DISTRIBUTION_AND_ONBOARDING.md).

## Controls and input

The touch interface is designed as a full-bleed landscape overlay:

- **Left thumb:** movement stick plus SCORE, USE, PREV, and NEXT utility
  directions.
- **Right thumb:** look/aim stick, FIRE, ALT, JUMP, and DUCK.
- **Menus:** a persistent `•••` button opens host settings; MENU opens the
  original Unreal interface.
- **Customization:** opacity, scale, handedness, visibility, drag/pinch layout
  editing, saved profiles, and restore defaults.

Touch gameplay, Xbox controller play and hot-connect, hardware-keyboard text,
UTP virtual-keyboard text entry, Gameplay-mode WASD, captured mouse/trackpad
look, pointer buttons, and simultaneous controller plus keyboard/pointer play
have been exercised on physical hardware. The three-dot panel explicitly
switches between Menu and Gameplay routing, captures/releases the system
pointer, and cycles persistent 20%, 35%, 50%, 75%, and 100% speed presets.

### Input boundaries

- Gameplay WASD and relative pointer look require **Gameplay Controls** mode;
  **Menu Controls** routes the same devices to Unreal's original UI.
- Gyro aiming is not included in Preview 3.
- Xbox controller startup and hot-connect are physically accepted. Other
  extended controllers may use the same Apple profile but are not part of the
  current hardware acceptance matrix.
- Pointer wheel/scroll behavior has not been separately accepted on hardware.

## Online play

Yes—UTP uses the original v469 server browser and protocol, and the current
build has connected to real community Unreal Tournament servers. It has
populated live listings, joined unmodified servers, downloaded data-only
packages, reached player possession, exercised combat and respawn, survived a
natural map transition, and disconnected through the original menu.

<details>
<summary><strong>See the original server browser running in UTP</strong></summary>

![The original Unreal Tournament server browser populated with community servers in UTP](readme/utp-server-browser.png)

This current development screenshot shows the original OldUnreal v469e
browser populated with live community listings. Server names, availability,
player counts, and ping values change over time.
</details>

The original-protocol server path is proven. Physical-device networking edge
cases, observer-confirmed chat, background behavior, and clean reconnect remain
narrow follow-up checks tracked in
[`docs/NETWORK_COMPATIBILITY.md`](NETWORK_COMPATIBILITY.md).

## What works today

Current repository evidence includes:

- reproducible inspection of the official OldUnreal v469e Apple Silicon
  baseline and all eight recursively discovered native images;
- build-time preparation of an iOS-platform ARM64 engine candidate without a
  runtime JIT;
- a UIKit host with a full-bleed FruCoRe Metal surface on iPhone and iPad
  Simulator targets;
- repeated physical-iPhone and physical-iPad builds with successful signing,
  installation, launch, gameplay, touch input, and audio;
- usable touch combat and physical controller play on real hardware;
- captured mouse/trackpad look with persistent speed presets, gameplay WASD,
  pointer buttons, and simultaneous Xbox controller input on physical iPad;
- touch movement, aim, FIRE, ALT, USE, JUMP, DUCK, PREV/NEXT, SCORE, and the
  original Unreal menu;
- editable touch layout, opacity, handedness, saved profiles, diagnostics,
  lifecycle recovery, keyboard/controller bridges, and a compact host menu;
- first-run **Get Game Data** and **Import Files** flows with explicit consent,
  pinned verification, data-only extraction, transactional install, and
  temporary-file cleanup;
- the original v469 online server browser, public-server join, data-only
  package download, combat, death/respawn, map transition, and clean
  disconnect in Simulator; and
- a final-package iPhone Simulator session that held one engine process for
  more than 30 minutes and survived three Home/reopen cycles.

The game itself works on physical iPhone and iPad. Hardware and virtual-keyboard
text entry, Xbox controller startup/hot-connect, Gameplay-mode WASD, captured
mouse/trackpad look and buttons, adjustable pointer speed, and simultaneous
controller plus keyboard/pointer play are physically accepted in Preview 3.
Narrower known issues, including wheel behavior, UI scaling, shadow fidelity,
and audio-route interruption, are tracked in
[`docs/KNOWN_ISSUES.md`](KNOWN_ISSUES.md).

## Known Preview 3 limitations

- Original UWindow menu text remains small at the engine's maximum GUI scale.
- Some projectile, shadow, or alpha effects can render as large black polygons.
- Physical-device server-browser compatibility is less broadly exercised than
  the proven Simulator and direct-connect network paths.
- Audio-route interruptions, long background/resume cycles, long-session
  thermals, memory pressure, battery use, and broader device/peripheral coverage
  remain preview validation work.
- UTP requires iOS/iPadOS 17 or later. It is not available through TestFlight,
  the App Store, or a one-tap website install.

See [`docs/KNOWN_ISSUES.md`](KNOWN_ISSUES.md) for the engineering ledger.
