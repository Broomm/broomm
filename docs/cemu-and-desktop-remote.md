# Cemu and desktop Remote screen

## Setup and use

This branch uses [Broomm Cemu 1.0.2](https://github.com/Broomm/broomm-cemu/releases/tag/broomm-1.0.2)
on macOS ARM64 and Intel and upstream Cemu 2.6 on Linux x64 and Windows x64. Cemu has no reviewed
Linux ARM64 package. Android is a client; Android hosting remains deferred.
Use matching current Broomm builds on both devices for Wii U geometry.

1. In Emulator Settings, select Wii U → Cemu → Set up or Verify setup.
   Confirm the reviewed download. Updates are manual. Existing macOS Cemu 2.6
   installations remain recognized and still require Rosetta on Apple Silicon.
   Linux needs the desktop libraries required by the
   official Ubuntu 22.04 ZIP, including GTK3, OpenGL/GLU, X11/Wayland and Bluetooth
   libraries; Broomm does not install OS packages. Windows uses the normal x64
   desktop host without a controller driver or administrator installation.
   On macOS, Broomm fills a missing `Graphic/api` with Metal (`2`) for
   the fork and Vulkan (`1`) for 2.6. The private launcher copies existing
   settings on upgrade. To change a saved Vulkan preference, use Open emulator →
   Options → General settings → Graphics → Graphics API → Metal, then quit Cemu.
   The macOS adapter supplies Cubeb (`Audio/api` = `3`) and the system output
   (`Audio/TVDevice` = `default`) for missing settings. It also repairs the
   DirectSound (`0`) and empty TV device pair Cemu writes on closing an older
   profile. Before game launch, the macOS host resolves explicit Cubeb TV
   and GamePad device UIDs through CoreAudio and checks for live output
   streams. Cemu 2.6 can hang on exit during audio initialization if a
   selected device is absent. For each absent output, Broomm journals its
   UID with any temporary window settings before substituting `default`.
   A failed query stops launch with guidance. Disabled outputs stay disabled.
   Microphone and volume settings remain untouched. After writer exit or
   on recovery, restore only outputs still set to the temporary default.
   Selecting another device or disabling output during play takes precedence.
   To permanently switch to Default Device, use Open emulator outside play.
2. Install a WUA game or a decrypted game containing code/*.rpx and code/app.xml
   through the normal RomM library flow. An RPX's app.xml and optional meta.xml
   must identify the same base title. On first WUA launch, Broomm briefly opens
   a separate no-game Cemu profile to scan native archive metadata, then closes
   it normally. Only a unique base title for that exact file can select saves.
   Cloud-save actions require that initial inspection; metadata failure never
   becomes an empty save. WUD/WUX keys and Wii U add-on installers are outside
   this milestone. Keep the code/content/meta tree together for decrypted games.
3. Keep host Broomm open. Its server runs from startup, including onboarding;
   the Host button only shows addresses, port 43187 and the connection code.
   On Linux, start the packaged application with `GDK_BACKEND=x11 ./broomm` in
   an X11/XWayland desktop. Native Wayland capture reports an explicit error.
   Allow LAN TCP/UDP discovery and WebRTC media through the local firewall.
4. Connect the client before launching the game, using discovery, a recent host
   or a manual IP:port. The controller navigates host Broomm immediately. Launch
   Wii U and join with L1+R1. Press the chord again or select an illustration
   to switch between GamePad and Pro Controller. Hold Start and release.
   Cemu reads the controller profile at startup, so the choice lasts until
   the game closes. Replacing the physical controller keeps the type.
   The primary Cemu window remains on the
   host; its GamePad View goes to the client. On macOS, grant Broomm Screen
   Recording permission. Use Retry screen after correcting a capture problem.
5. With GamePad selected, touch the image to use the GamePad screen. The client fits a 16:9 image above
   its controls and maps it to 854×480, rejecting letterbox touches. Buttons,
   sticks, analog triggers and touch use Cemu's loopback DSU client; no virtual
   OS device is created. Pro Controller uses the same source without touch.
   Both modes support one player. Gyro, rumble and multiplayer remain
   outside this milestone. R3+Select opens Broomm's game menu.
6. Switching away from a focused game opens the pause menu on macOS,
   Windows and supported X11 desktops. Choose **Resume** to continue with
   the same assignment. On macOS the local GamePad reports neutral input
   while another application is active.
   Disconnecting an assigned controller pauses and requires rejoining. Close the
   game normally to finalize cloud progress and restore temporary window settings.
   If a native writer survives, Broomm keeps its lock and progress for recovery;
   it never treats a timeout as confirmation that the writer exited.

Linux also implements best-effort secondary-window WebRTC capture and process-
local forwarded controller input for the existing melonDS/Azahar runtimes.
Windows currently launches/hosts Cemu only; adding Windows melonDS/Azahar
requires their managed runtime adapters. Touch forwarding on Linux/Windows is
currently Cemu only. macOS melonDS touch remains supported. Audio and Azahar
touch remain deferred. No Linux/Windows gameplay acceptance is claimed.

## Storage, ownership and cleanup

Cemu uses Broomm-owned versioned launch copies under
`profiles/<profile>/emulators/cemu/launcher/<executable hash>/`. macOS portable
settings sit next to Cemu.app; Linux/Windows settings are in Cemu/portable.
Settings changes never target the original installation. The stable
`user/mlc01/` lies outside those versioned copies. Ordinary cloud bundles contain
only this base title's account 80000001 and common save directories in
`mlc01/usr/save/00050000/<title low>/user/`; other accounts, title IDs, console
keys and installed content are excluded. There are no supported Cemu save states.
Native title identity is independent of RomM names and file basenames.

`cemu-remote-layout.json` records owned window preferences and their exact old
anchor before modification; restoration preserves unrelated native preferences.
Version 2 also records the main window position and size and the GamePad
position. Recovery reads version 1 journals using only the five preferences
they recorded. Keep the journal until the emulator exits and restoration
completes. Reset emulator
settings removes known settings, controller profiles and shader/catalogue caches,
while retaining the MLC, console identity and unrelated files. Managed removal
preserves profiles and progress, as for the other adapters. Normal setup uses the
reviewed package recipe; arbitrary or differently signed Cemu installations are
not accepted as equivalent reviewed builds.

Logs use the existing Broomm log and session diagnostics. Native receipts contain
process birth, writer admission and sequence information; a stale receipt cannot
stand in for current kernel pause state. Never remove session/writer lock files
or manually delete launcher directories while an emulator might still be open.
Recent hosts remain in remote-screen.json, shared with the earlier feature.

## Native implementation and provenance

Dart owns configuration, DSU, title inspection, save handling and lifecycle.
Original Broomm C/Objective-C/C++ interop only admits an actual native writer,
observes process state, changes kernel pause and operates owned windows.
On macOS the bridge also redirects Darwin's user cache directory query to
the existing private Cemu cache. The sandbox remains unchanged. Metal can
reuse compiler data without writing to a standalone Cemu installation.
For Cubeb's default and HAL output units the bridge requests at least
4096 frames of render capacity when the original request is smaller and
positive. It retries the original request if the unit rejects the increase.
This leaves hardware buffer sizes, volume and device selection alone.

No Cemu implementation code is copied into these sources. Build recipes are
`tool/build_bridges.sh`, `tool/build_linux_bridges.sh`, and Windows runner CMake;
no compiler or test runtime is needed by packaged users. Windows packages ship
broomm-cemu-guard.dll and broomm-cemu-run.exe with a static C++ runtime;
thread notifications remain enabled as required by Microsoft's
[static CRT rules](https://learn.microsoft.com/en-us/windows/win32/api/libloaderapi/nf-libloaderapi-disablethreadlibrarycalls).
The helper temporarily breaks at the verified AMD64 PE entry point, restores
its original byte/instruction pointer, and admits the writer before application
entry. It does not suspend the initial loader breakpoint: Windows serializes
remote-thread startup behind loader initialization, which would deadlock that
admission. See Microsoft's [CreateRemoteThread lifecycle rules](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-createremotethread)
and [process debug event fields](https://learn.microsoft.com/en-us/windows/win32/api/minwinbase/ns-minwinbase-create_process_debug_info).
Only the retained pre-entry child is terminated after failed admission; normal
sessions always request native closure and wait for actual exit.

Reviewed upstream: [Cemu v2.6](https://github.com/cemu-project/Cemu/releases/tag/v2.6),
source tree a6fb0a48eb437a8a41c13b782ac8ae0433bf8f98, MPL-2.0.
Cemu is downloaded after explicit setup, not bundled into Broomm. Preserve its
upstream license/notices in the private copy. Package URLs, sizes and SHA-256
are pinned in each host's tested-builds.json; inventories include package files.
macOS uses the reviewed exported CafeSystem globals; Linux uses reviewed ELF
writable-data offsets and verifies mapping bounds; Windows uses the exported
gameMeta_getTitleId. These are build-specific capabilities, never addresses from
an imported setup JSON. The native main-window FPS title additionally confirms
renderer startup before offering the pairing gate.

The XML package decision and upstream protocol evidence are in
[the research record](research/cemu-remote-screen.md). Approved xml 7.1.0 is pure
Dart/MIT; pubspec.lock pins its dependencies. XML input is size/depth bounded,
DTD/entity declarations are rejected and malformed settings preserve prior data.

## Startup and window handoff

After application admission, the host reports missing game, bridge or DSU
readiness once at 90 seconds. A late ready game can still start. Cancel launch
requests normal closure and preserves writer exclusion. A missing game title
neutralizes input. Automatic closure requires fresh idle observations over
two seconds with the application window present and the process unpaused.
Linux and macOS use Cemu's running flag. Windows checks the pinned 2.6 idle
caption, excluding the loading and FPS captions.

Windows temporarily places the launcher above a confirmed paused game and
removes that priority on hide or normal presentation. Each play revision
requests foreground access for the verified child and raises its primary
window. Windows can decline foreground activation. Disconnecting a guest
cancels held GamePad touch immediately, even during the minimum tap duration.

## Controller profiles

Broomm writes one private `controllerProfiles/controller0.xml` before
launch. Cemu 2.6 uses different mapping IDs in its
[GamePad](https://github.com/cemu-project/Cemu/blob/v2.6/src/input/emulated/VPADController.h)
and [Pro Controller](https://github.com/cemu-project/Cemu/blob/v2.6/src/input/emulated/ProController.h)
definitions. The Pro profile skips Home (11) and shifts D-pad, stick clicks
and stick directions by one. DSU source IDs stay the same. The host waits
for the correct title, DSU reader, confirmed pause and controller release
before starting play. A missing assignment returns to pairing.

## Verification boundary

[Cemu revision 5ccb920e](https://github.com/Broomm/broomm-cemu/tree/5ccb920ea3c8f1eb679b5368840fbe3ca72ecabe)
builds on upstream fa7a265e. The Metal handle borrows the AppKit view’s layer.
Destroying a temporary handle previously released it during setup, causing
signal 11 at window teardown. Both published DMGs matched the release
checksums and GitHub digests. The setup manifests pin the archives and
inventory each prepared app. Sources, licensing and build steps are in the
tagged repository. The DMGs are ad hoc signed.

On macOS 27.2.1, Apple M5 Pro, isolated copies of Pokémon Rumble U and
Twilight Princess HD reached their expected WUA titles with neutral DSU
input and default Cubeb output. Stack samples confirmed Metal rendering.
Both ARM64 and Intel under Rosetta closed cleanly via the paused overlay
for both games with Pro Controller and for Pokémon with a separate GamePad
window. ARM64 also passed a repeat, an Objective-C zombie diagnostic and
a normal application quit. All nine runs released the writer lock and
returned status 0 in 157–196 ms after the quit request. These checks used
fresh MLCs without cloud sync. Intel hardware, physical controls, audible
output and visual correctness still require direct verification.

Local macOS automated checks exercised real official Cemu 2.6 (Intel under
Rosetta) in an isolated no-game profile: private portable creation, kernel writer
lock/birth inspection, kernel pause/resume, rejection of changed birth identity
and normal exit. Controlled tests exercise DSU's actual UDP wire format and
expiry, pairing cancellation, exact window capture identity, native save/account
boundaries, reset preservation and interrupted layout restoration. Isolated
Pokémon Rumble U launches under Rosetta confirmed both profile types and
DSU subscriptions. Physical control response in a Pro-compatible game,
GamePad rendering, cloud round-trip and native Linux and Windows behavior
require separate verification. See IMPLEMENTATION.md for the current status.
