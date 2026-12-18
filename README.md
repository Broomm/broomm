# Broomm

## Remote screen preview

Remote screen is built into Broomm. This branch adds Cemu/Wii U to macOS,
Linux x64 and Windows x64. Linux also has best-effort melonDS/Azahar hosting.
See the [Cemu setup and verification guide](docs/cemu-and-desktop-remote.md) for
prerequisites and the distinction between implemented and verified behavior.
Current branch builds and CI are tracked in [PR #23](https://github.com/Broomm/broomm/pull/23).
macOS also hosts melonDS 1.1 and Azahar 2126.1.2.
The client UI and protocol work on Android and desktop hosts. Native device
acceptance is tracked in [the verification record](docs/remote-screen.md).

1. Open Broomm on the host computer. Its TCP server starts on port **43187** immediately,
   including before RomM sign-in and while a game is running. Keep Broomm open.
   In Home's top row, choose **Remote screen → Use this device as a host** to
   view local addresses and the connection code.
2. On another device on the same LAN, open **Remote screen → Use this device as
   a remote screen**. This is also available from onboarding. Choose a nearby
   host or enter its IP and port, then enter the connection code. Discovery uses
   UDP port 43187 and may be blocked by the router. Manual connection uses TCP.
   Successful connections appear under **Recent hosts** on later visits.
3. Connect the client controller. Its input now navigates Broomm on the host.
   The client displays **Waiting for a compatible emulator to be launched.**
4. Launch a game using melonDS, Azahar or Cemu from the host's installed library.
   Join the forwarded controller in the existing pairing screen with L1 + R1,
   then hold Start to play. The desktop uses the main screen and the client
   displays the secondary window. Connect before launching the game so its
   separate windows are prepared. melonDS maximizes both windows without
   fullscreen and raises the primary when play begins. The tablet image fills
   the available area above the connection controls, preserving its aspect ratio.
   Tap or drag that image to use the DS touch screen; releasing or leaving the
   client clears touch. Presses in the surrounding letterbox do nothing.
5. Grant Broomm Screen Recording permission when macOS requests it. If capture
   needs attention, use **Retry screen** on the client after correcting the
   permission. An English Azahar secondary-window title is required by this
   preview's window selector. Keep the secondary window available while testing.
   Use the current Mac and Android previews together for the revised streaming
   path. Matching previews use WebRTC with up to 2560×1920 capture and up to
   60 fps, subject to emulator updates, decoding and LAN
   bandwidth. A stream that starts without frames shows a retryable message;
   an active-stream caption appears only after video arrives.
   Use the current Mac preview for the higher-resolution source. On macOS 14+
   the stream is capped to the actual rendered game area; a smaller source
   window cannot supply extra detail. The Android preview also removes the
   native full-window focus border after keyboard/controller input, including
   in dark mode, while retaining Broomm's focused-control outlines.
6. Choose **Disconnect** on the client to return to the host list. Lost assigned
   controllers follow Broomm's normal pause and pairing flow. Close the game
   normally to finalize progress and restore its previous layout.

Use a trusted local network. This preview transmits its connection code,
controller input without encryption. Negotiated WebRTC media is encrypted by
WebRTC; older peers retain the unencrypted JPEG compatibility path. The preview
uses direct LAN media with no configured STUN/TURN service. The local firewall
must allow its media connection as well as TCP/UDP port 43187. It supports one client and
one source controller. melonDS supports single-touch input. Cemu adds single-touch GamePad input. Azahar touch, forwarded audio, native
Wayland capture, other Windows emulator runtimes and Android hosting remain future work.

Recent hosts and the local connection code are stored in `remote-screen.json`
inside Broomm's application data directory. Logs use the existing `broomm.log`.
Temporary screen settings have a `remote-layout.json` recovery journal in the
emulator's private profile root. Quit Broomm on every instance before removing
`remote-screen.json` to clear remembered hosts and generate a new host code.
Leave any layout recovery journal in place until the emulator has closed and
Broomm has restored it. No controller driver installation is required.

For a stalled/choppy stream, reproduce it for at least ten seconds, then inspect
the Mac's `broomm.log`. Five-second `Remote WebRTC` records report dimensions,
codec implementation, frame rates, drops and packet loss; `WebRTC source`
records report the native capture rate. Legacy `Remote video` records separate
JPEG capture/encoding, socket sending, and the client's receive/decode rates. The
client reports diagnostics back to the host. The controller remains usable
when video fails. Use **Retry screen** to recreate capture and the media peer;
reconnect if the LAN control connection itself closes. Inspect the current
[verification record](docs/remote-screen.md) for native/device acceptance.



### Install the Android preview over USB

Enable USB debugging on the Android device, connect it and accept its debugging
authorization prompt. Download the Android artifact from the PR's successful
build job and extract its APK. With platform-tools installed, check the device
and install while retaining existing Broomm data:

```sh
~/Documents/platform-tools/adb devices -l
~/Documents/platform-tools/adb -s DEVICE_SERIAL install -r /path/to/Broomm-android-universal.apk
```

Expect the tablet to appear with status `device` and installation to report
`Success`. If no device appears, toggle USB debugging, reconnect and check for
the authorization prompt. Close the old Mac Broomm/game normally before opening
the matching new preview. Connect the tablet first, then launch a game; verify
image detail/frame rate, the enlarged view, taps/drags and normal Close game flow.
These user observations complete the device acceptance; a successful APK build
does not.

The first WebRTC Android preview (code 1210) crashes when video starts because
of missing network permissions. Use code **1212 or later** for that path. The
corrected permissions are granted during installation; reconnect to the existing
WebRTC Mac host after updating.

PR CI builds use runner-local debug signing, which can differ between runs.
If Android reports `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, use a build signed with
the installed app's retained key. Uninstalling to change keys erases app data
and requires the owner's explicit approval. The local Galaxy preview retains
its private key under `.tool-cache/galaxy-preview-signing/`; preserve that
ignored directory for later updates and keep its contents private.

### Check desktop pause and resume

Launch a game, join a controller and hold Start. Once the game has focus,
switch to another app with Command+Tab on macOS or Alt+Tab on Windows
or X11. Return to Broomm if necessary. The pause menu should show
**Resume** first. Select it and verify that your existing controls still
work without joining again. Repeat with **R3 + Select/Back** and try
**Controller pairing** to change a mapping. Disconnect an assigned pad
to check that pairing still opens for a real disconnect. On Linux this
focus check needs an X11 window manager that reports the foreground
application. Native Wayland does not expose that information here.

### Wii U desktop checks

Use the [Cemu prerequisites and setup](docs/cemu-and-desktop-remote.md).
On macOS, open **Emulator Settings → Wii U → Cemu** and choose **Verify setup**
(or **Set up** on a fresh install). Confirm the **Broomm 1.0.2** download.
This installs [the matching native build](https://github.com/Broomm/broomm-cemu/releases/tag/broomm-1.0.2)
in Broomm storage. Apple Silicon no longer needs Rosetta for this version of Cemu.
Your profile keeps its saves and any saved graphics selection. New profiles
default to Metal. If you used Vulkan before, choose **Open emulator → Options →
General settings → Graphics → Graphics API → Metal**, then close Cemu normally.
Launch from Home and check the affected scene. Quit through the pause overlay
and reopen the game. To switch back, select Vulkan in the same menu.

Select **Play** and press **L1 + R1** to join before Cemu starts. Press
both again to switch between **GamePad** (default) and **Pro Controller**,
or select either illustration. Check the live diagram, use **L3 + R1** to
swap face buttons if needed, then hold **Start** and release. Broomm launches
Cemu with one controller. Use GamePad for touch or games that require it.
To change type, close the game and launch it again. Reconnecting a controller
during play keeps the current type.

For audio, close the game normally and relaunch it with the updated build.
On macOS, Cemu should play TV audio through the Mac’s default output.
Check **Options → General settings → Audio** for **Cubeb** and TV
**Default Device**. To check fallback on macOS, select connected headphones
for TV output, close Cemu, then disconnect the headphones and launch a
game. Expect sound on the Mac’s current default output. Quit the game,
reconnect the headphones and launch again. Expect sound on the headphones.
Broomm checks at game launch and preserves disabled outputs and volume
settings. It never changes the system output or volume.

On macOS, quit the previous build and open the extracted `broomm.app`.
Launch the same Wii U game twice, closing it normally between launches.
Listen for TV audio on the selected output. The first launch may compile
shaders. Later launches can reuse Metal data under
`~/Library/Application Support/Broomm/profiles/<profile>/emulators/cemu/cache/`.
No Cemu reinstall is required. Reset emulator settings clears this cache
and preferences, so avoid resetting when comparing startup times.

Before connecting, use **Open emulator** to place the main and GamePad
windows at recognizable sizes and positions, then close Cemu normally.

1. Connect a remote screen. Select Play, join a local controller and start
   with GamePad selected. If startup takes 90 seconds after Cemu opens,
   check the message for the missing game or controller connection.
   Wait for slow initialization or choose **Cancel launch**.
2. Hold a touch on the remote device and disconnect
   it. The touch should release while the local controller keeps working.
3. Press **R3 + Select/Back**. The menu should appear over the paused game.
   Resume, then repeat in fullscreen without a remote device. On Windows the
   launcher should disappear during gameplay and return after exit.
4. Close the game normally and use **Open emulator** to check the original
   geometry. Close Cemu again to release the private profile.

## Home and save-sync preview

[Download the universal macOS preview](build/releases/Broomm-macOS-pairing-picker-focus.zip).
Quit Broomm and any running game normally, unzip the archive, then open
`broomm.app`. The preview uses the existing Broomm Application Support folder
and saved profiles. It is ad-hoc signed and uses a development update identity.
Keep the data folder when removing the preview.

1. On Home, use Left/Right to move along the game rail. Game Store stays first.
   The selected tile grows gradually and settles near the left edge,
   including at either end of the rail. The platform badge and title appear
   to its right, wrapping below when needed. The game artwork sits beneath
   the tile, aligned with Play and Options. Shorten the window to see those
   buttons move to the right of the logo and align with its bottom edge
   while Home stays vertically fixed.
   When RomM supplies a supported
   platform icon, it appears inside the Play button to the left of the label.
   Game Store aligns its title and Open button with the tile. A completed download or
   successful game launch moves that game to the front of the installed games.
   Reopen Broomm to confirm the order persists. To verify icon caching, select
   a playable game with **Show artwork** enabled, then reopen it on Home
   while offline. The icon also appears for games without a Home logo.
   If the illustration is unavailable, use the text badge
   beside the game's name.
2. Press Up from the rail for Settings, Emulator Settings, Downloads when a
   queue exists, and Update Broomm when a release is offered. These shortcuts
   start at the selected tile’s left edge. The two settings shortcuts
   appear first and show their names beside their icons. Down returns to
   the selected tile. The mint-to-teal focus ring follows controller and
   keyboard focus across the UI, including on the profile picker.
3. Under **Broomm settings → Appearance**, use the **UI scale** and **Logo
   scale** sliders to choose 25% through 400% in 25 percentage point steps.
   Press left or right on the controller or keyboard, or drag and release
   to apply the displayed percentage. On a 4K TV, try 200% UI and 100% logo
   first. The logo scales with the UI, and its own slider adjusts only the
   Home game logo. Artwork fits around the Play and Options controls.
   If a smaller window limits the UI scale, the slider shows both the
   saved choice and the percentage in use. Enlarge the window to restore
   the saved size automatically. Set both sliders to 100% to reset them.
   **Logo spacing** offers Very close, Close, Default, Far and Very far.
   These preferences survive restart. Enable Reduce motion for instant tile changes.
   On Android, swipe in from a screen edge to reveal the system bars.
4. With a remembered profile offline, select the cloud-off icon beside the
   profile to retry RomM. A successful retry removes the icon. Local games
   and pending in-game saves remain available offline.
5. Save in the game and close the emulator normally. Verify a new BROOMM
   version in RomM when the ordinary save changed. A save-state-only change
   stays on the device. See [the cloud-save walkthrough](#verify-managed-cloud-saves)
   and [implementation and verification](IMPLEMENTATION.md#bottom-aligned-home-actions--2026-11-10).

### macOS fullscreen overlay check

Start a downloaded game in a configured macOS emulator. Try one launch with
fullscreen enabled in the emulator settings, and another where you launch
windowed and enter fullscreen during gameplay.

For Ryubing, keep **Start Fullscreen** enabled and check that the pairing
screen becomes usable after Ryubing hides. Hold **Start** after pairing to
return to fullscreen, then use the in-game shortcut below.
Broomm retries a missed startup pause while Ryubing reports that it is
running. If the retry window expires, press **F5** in Ryubing to continue
to pairing or close the game from Ryubing.

1. Join your controller with **L1 + R1** and hold **Start** to play. On a short
   display, the controller diagrams resize and the pairing actions stay on screen.
2. In fullscreen, press **R3 + Select/Back**. The emulator should hide and
   Broomm's paused menu should become active.
3. Press **Start** to resume. Check that the same game window returns to
   fullscreen and accepts gameplay input. Open the menu again and select
   **Close game** to exit normally and keep your progress.

For Astris, use Apple Silicon with macOS 15 or later and select Astris in
**Emulator Settings → Nintendo Switch**.
The first launch after updating can briefly open and close Astris while
Broomm verifies which private in-game save belongs to the selected game.
If **Restore game save?** appears, choose **Restore recovery copy** to copy the
verified local save into Astris and continue through the usual cloud save check.
Press A, B, X and Y in pairing and check that the same labels register in-game.
See the [fullscreen verification](IMPLEMENTATION.md#macos-emulator-fullscreen-handoff--2026-11-12)
and [Astris controller status](IMPLEMENTATION.md#astris-face-button-mapping--2026-11-12).

CI's pinned Devbox bootstrap, local regression commands and disposable-runner
effects are documented in [the bootstrap walkthrough](docs/ci-devbox-bootstrap.md).

### Android first-run setup

On rooted Android, **Emulator Settings → Set up** prepares **Internal storage →
Broomm → Azahar** for Azahar, **Internal storage → citra-emu** for Citra MMJ and
**Internal storage → Broomm → PPSSPP** for PPSSPP's shared Memory Stick option.
Choose the named folder in Azahar or PPSSPP and select the same folder in
Broomm. Citra MMJ uses its fixed folder after you allow its storage permission
and reach its main menu. MMJ's shared-storage build expects `citra-emu` at the
root of internal storage. Keep your existing folder if you already configured
one. For the rooted PPSSPP route, choose **Skip for now / App Private Data**.

Save in the emulator, use **Quit** or **Exit** if available, and return to
Broomm. Play and save sync proceed automatically if Broomm confirms closure.
Otherwise choose **Yes** to let Broomm force-close the emulator on a rooted
device, or to confirm you closed it yourself on standard Android. **No**
returns to Home. If you decline sync, the game displays a warning on its
cloud icon. Choose **Play** again or use **Emulator Settings → Finish previous
game session** to retry. [Android save workflow](docs/android-installation-and-saves.md#session-and-cloud-behavior)

For DuckStation, **Download page** opens the official beta page. Download and
open its APK, confirm installation in Android, then return to Broomm. The
publisher asks apps to link to its [official beta download page](https://downloads.duckstation.org/android-testing/).

**2026-11-08 checkpoint:** rooted Android RetroArch now implements eighteen
platform routes with fifteen pinned cores. Native Thor checks cover the roster,
including Dreamcast VMU/state/preferences, two saved accounts and offline boot.
CI build 1104 passed the Thor gameplay smoke; build 1107 also passed a complete
read-only preservation audit after the standalone-inspector upgrade.
Multi-file disc transport remains a format follow-up;
see [scope and device evidence](docs/android-retroarch-cores.md).
PR #4 is merged. The [standalone Android increment](docs/android-standalone-root.md)
now includes rooted PPSSPP sessions, ordinary saves, states, account-private
settings/console identity and recovery. Build **1114** passed real Thor two-account
ordinary/state round trips, live-writer refusal, Return/normal-Exit task handling,
offline save/state retention and automatic later sync, plus complete external-app
removal/reinstall and private-profile restoration. Every restored preference
matched; the final RetroArch preservation audit passed. The
[PSP evidence](docs/android-ppsspp-thor-acceptance.json) records the exact APK,
inputs and limitations. PR #5's final build **1115** passed the packaged launch/Exit smoke and all CI
checks; PR #5 is merged. The next [DuckStation increment](docs/android-duckstation-root.md)
adds read-only initialized-storage inspection and reviewed-beta document handoff.
Build **1122** passed real-provider CHD boot and native state replay after
complete revocation, restart and regrant. Its publication identity uses the
installed record, taking 3–4 ms without rescanning the ROM. The
[handoff evidence](docs/android-duckstation-thor-handoff.json) records that
earlier check separately from the rooted sessions below.

PR #6 now contains the [rooted DuckStation transaction implementation](docs/android-duckstation-transactions.md):
private whole cards/states/preferences, BIOS provisioning, durable recovery and
removal backups. On a rooted Thor with the reviewed DuckStation beta, choose
**Emulator Settings → PlayStation → DuckStation → Set up** and allow Magisk
when prompted. If DuckStation has just been installed, open it once to let it
initialize. Play a downloaded PS1 game, save in-game, then choose **Close Game**
in DuckStation and return to Broomm. Broomm checks closure, syncs the private
cards to RomM, keeps compatible states on the device, and restores standalone settings. See the
linked walkthrough for the tested build, recovery steps and remaining checks.

The [rooted melonDS preview](docs/android-melonds-root.md) uses the reviewed
Android 2.0.1 GitHub build and raw `.nds` cartridges. Open melonDS once to
initialize it, then use **Emulator Settings → Nintendo DS → melonDS → Set up**.
Play from Broomm, save in the game and use melonDS’s Exit action before
finishing sync. The walkthrough includes requirements for the native save
location and what to do if Android keeps the app running.

The [rooted Dolphin preview](docs/android-dolphin-root.md) uses the official
2609a APK and default GameCube GCI or Wii NAND save locations. Open Dolphin once,
close it, then choose **Emulator Settings → GameCube** or **Wii → Dolphin →
Set up**. Use **Exit Emulation** after saving, then finish sync in Broomm.

For the [Azahar scoped-storage preview](docs/android-azahar-folder.md), use
**Emulator Settings → Nintendo 3DS → Azahar → Set up**. Open Azahar once,
select **Internal storage → Broomm → Azahar** or keep its existing user-data
folder, then exit and select the same folder in Broomm. On the reviewed APK, Magisk lets Broomm verify
Azahar’s configured folder. Save in the game, exit Azahar, and finish sync in
Broomm.

The [Citra MMJ preview](docs/mmj-shared-saves.md) verifies the standard
20251112 APK’s shared `citra-emu` directory on rooted Android. Finish MMJ’s
first-run legacy storage setup, exit it, then choose **Emulator Settings →
Nintendo 3DS → Citra MMJ → Set up**. Connect **Internal storage/citra-emu**.
Ordinary saves use RomM history. Legacy state files stay in native recovery.

The [rooted Eden preview](docs/android-eden-root.md) uses the official
0.2.1 Standard APK. Open Eden once, configure its keys and firmware, and
keep one console account with the default NAND and save locations. Then
choose **Emulator Settings → Nintendo Switch → Eden → Set up**. Quit
emulation before finishing sync in Broomm.

The earlier standalone Android milestone used a `0.1.20-dev` macOS preview.
See [the current build](#home-and-save-sync-preview) for this workspace.

Choose **Emulator Settings → PlayStation Portable → PPSSPP → Set up**. After
Android installs it, open PPSSPP, choose **Skip for now / App Private Data**, wait
for its menu and use **Exit**, then **Check setup**. If its first Exit reports a
settings-save failure, repeat a normal open/Exit. Play a downloaded PSP game;
save in-game and use **Android Back → Exit to menu → Exit** for automatic sync.
If preparation cannot verify shutdown, choose **Open PPSSPP → Exit**, then
**Check and play**. **Remove** uninstalls the external app and deletes its
standalone data; Broomm retains verified backups of its own private profiles for
same-APK/ABI reinstall. The linked current macOS package passed archive/universal/signature checks.
If Android discards older native shutdown evidence, the explicit Open/Exit
recovery above remains necessary; cached Java alone does not prove closure.

**Earlier 2026-11-05 checkpoint:** further Linux ARM64 troubleshooting is deferred.
Eden's startup/shutdown failures and Azahar's dual-screen Vulkan abort are
recorded in the [Thor investigation](docs/thor-gameplay-investigation.md).
The next milestone is [Android with root-backed storage access](docs/android-installation-and-saves.md#next-milestone-root-backed-storage-access).
Implementation now includes [read-only inspection and a GBA root-save route](docs/android-root-access.md);
the complete in-app save/upload/restore acceptance remains pending. The first device/game-system
target is the owner's **Thor running Android with GBA through RetroArch/mGBA**.
Pushes to `main`
start the normal [release workflow](https://github.com/Broomm/broomm/actions/workflows/release.yml).

[Broomm v0.1.15](https://github.com/Broomm/broomm/releases/tag/v0.1.15) is published
from `79ef7e8`; [all CI gates and five target packages passed](https://github.com/Broomm/broomm/actions/runs/42053405473).
The [official macOS package](https://github.com/Broomm/broomm/releases/download/v0.1.15/Broomm-0.1.15-macos-universal.zip)
is universal and ad-hoc signed, not notarized. The local preview below remains
available separately with development-build automatic updates disabled.

The earlier setup preview includes root inspection, APK-install permission handling,
downloaded-APK path/visible-feedback corrections, Magisk root-namespace handling
and the first GBA root-save connection,
preserves the owner's emulator fullscreen/window preferences, and retains the
[Eden launch/save-account fixes](docs/eden-save-account-repair.md) and
[Thor input fix](docs/linux-input-performance.md):
[Download the macOS build](build/releases/Broomm-macOS-android-setup-preview.zip).
It is version `0.1.16-dev`, ad-hoc signed, uses the normal application data folder
and has development-build automatic updates disabled. Existing malformed Eden
save directories need the documented save-preserving repair before retesting.

On Android, choose **Inspect root access** at the top of **Emulator Settings**,
select an installed emulator if asked, then choose **Request root inspection**.
Review the root manager's prompt. Expect verified
package/user/directory metadata or an actionable error. **Cancel inspection**
and closing the dialog discard the request. Reports are temporary and do not
connect saves; The shared-folder route is available inside **Set up**. No game,
emulator settings or progress files are changed. No cleanup is needed beyond
closing the dialog; root-manager permission history is managed there.
For the Thor's Magisk route, inspection uses the command-local global mount
namespace (`su -M`) so Android's app isolation does not hide RetroArch's directory
after a root grant. It does not change Magisk settings. Root managers without
that option fail visibly. The exact script has been checked under Broomm's UID
and app namespace on Magisk 31.1; the owner confirmed successful in-app
read-only inspection with build 1036 on the Thor.

On Android, open **Emulator Settings** and choose **Set up** on a compact
emulator card. Setup guides APK installation, the emulator's first open and
save access. Finish the emulator's first-run permissions and close it before
continuing. A configured card offers **Verify setup**, **Open emulator** and
**Set as default**.

For GBA/mGBA or SNES/Snes9x with RetroArch on a rooted device in Android user 0,
**Set up** requests Magisk access, reuses or installs the reviewed platform core and
connects saves automatically. Allow root access if prompted. If asked, use
**Open emulator**, wait for RetroArch's main menu, then quit it. Setup checks
closure and its bundled resources on return. Other systems use the shared-folder
instructions inside Setup. If root is unavailable, choose **Use shared folder**
in the setup dialog. GBA, SNES and shared-folder RetroArch routes keep independent save
connections.

**Verify setup** also offers **Install APK…** and **Get APK** for explicit
reinstallation or a selected compatible APK. **Remove** asks Android to uninstall
the selected external app, including its settings, cores and standalone saves.
Broomm clears that emulator's connections and defaults after confirmed removal,
while retaining Broomm's saved progress and downloaded games. If interrupted,
choose **Finish removal** to finish cleanup.

Install Minish Cap from your RomM library, then launch it from Home. Sessions
use separate profile/game files beneath RetroArch's
private `files/Broomm` directory; your ordinary standalone saves remain intact.
If the first-run resources are still missing when you choose **Play**, use
**Open RetroArch**, then quit it and choose **Check and play**. The first-run
check happens before Broomm starts save synchronization.
The rooted route stages a verified copy of the selected `.gba`, `.sfc` or `.smc` in that private
directory for RetroArch to open by path. Finishing the session removes the
staged copy.
Broomm reuses the root connection through play and sync while its Android
activity remains open. The first root save action after reopening can prompt
through Magisk again.
Choose **Play** with RetroArch closed to launch directly. After saving in-game,
choose **Quit RetroArch** and return to Broomm. It syncs automatically after a
verified normal exit. Switching back while RetroArch is still running leaves
the session active. If the exit cannot be verified, use **Review and finish
session** after quitting RetroArch. Retain pending recovery data and follow the
[full walkthrough and validation limits](docs/android-root-access.md#rooted-gba-route-implementation-and-validation-status).
Rooted GBA and SNES sync in-game saves. Create or load local states from
RetroArch's Quick Menu. State files and thumbnails stay in the APK, ABI and
core-specific group on this device. For a verified-archive mismatch, install
a compatible platform core in RetroArch and retry **Set up**.

After an offline restart, choose your saved server and profile. Previously
verified local games remain playable. Pending progress stays with that account
until it reconnects. Select the **offline retry** icon beside the profile to
retry immediately. A revoked sign-in requires signing in again.

If the card says **Emulator app not installed**, first choose **Install** (or
**Install APK…** for a file you already have). Broomm now checks its APK-install
permission before proceeding. If Android settings opens, enable **Allow from
this source** for Broomm and return; the original action continues automatically.
Denial stops it with a retry message. Granting permission does not itself install
the emulator; approve Android's subsequent installer, then refresh installed
apps. This permission is separate from root and is reused while granted.
Keep the installation dialog open: it shows permission guidance and download
progress with **Cancel download**. A failed preparation stays in that dialog
with **Try again** and **Close**, even when the GBA card is far down the page.
The system installer opens only after the download and package checks finish.
Downloads are private temporary files in Android's Broomm storage under
`files/broomm/android/apks`; failure/cancellation removes the partial APK, and
returning from the system installer removes the handed-off APK. Existing
emulators and their saves are preserved.

Prerequisites, exact commands, log/scratch locations and cleanup are in the
[walkthrough](docs/android-root-access.md). The initial inspection increment passed
569 Flutter tests plus Kotlin/process/CI checks. The permission follow-up passed
572 tests, then 31 affected cases after tightening concurrent-store exclusion;
analysis and Kotlin compilation pass. The handoff/dialog correction passes all
575 Flutter tests (one existing Linux-only skip), native JVM path regressions,
Android bridge compilation, analysis and workflow/shell lint.
The macOS ZIP and source/extracted
signatures are verified, with all seven Mach-O files universal. It cannot
exercise Android root access. PR #1's build 1033 was installed on the Thor
(Android 13, user 0) after the owner approved replacing the differently signed
preview and erasing Broomm's local data. The owner confirmed the permission
settings handoff; app-op readback and the app log confirm grant and complete
RetroArch downloads. The native handoff then rejected the wrong staging-root
expectation. Build 1034 corrected that layout but still rejected Android's
system directory alias inside Broomm's isolated mount namespace. The latest
correction resolves the trusted OS root while continuing to reject links inside
APK staging; native regression cases reproduce the device's namespace layout.
The owner subsequently confirmed successful RetroArch installation with build
1035 and successful in-app root inspection with build 1036. The next acceptance
gate now has a verified mGBA core/configuration and an owner-created Minish Cap
save. The remaining gate is the complete Broomm save/upload/restore/load round trip.

The [Thor gameplay investigation](docs/thor-gameplay-investigation.md) separates
the Eden/Azahar native crashes from Broomm's presentation changes. When Broomm is windowed,
use **Emulator Settings → Open emulator** to choose the profile's usual display
mode where supported. Fullscreen Broomm now requests fullscreen gameplay
for that launch. See the [desktop check](#desktop-fullscreen-check).
This preview does not silently apply the diagnostic CPU/lease
workarounds; physical gameplay and the reported melonDS width require owner
verification. The Mac archive and extracted app signature are verified; it is
ad-hoc signed and not notarized. User data and emulator installations are not
replaced by extracting the app.

The same preference correction is staged on the Thor at
`~/Downloads/Broomm-Linux-arm64-emulator-preferences-preview/broomm`;
close the existing Broomm before opening that binary. The November 5 Gaming Mode
capture observed this preview running through Steam. Alternatively,
[download the ARM64 Linux archive](build/releases/Broomm-Linux-arm64-emulator-preferences-preview.tar.gz),
extract it into a new directory, and open `bundle/broomm`. Keep its `lib/` and
`data/` directories together. Native dependency, bundled-asset and staged-file
readback checks pass. Removing the extracted preview directory cleans up the
preview without deleting the normal Broomm data folder.

Single-core Eden survives short private startup tests, but the owner's next
single-core retry still hangs during first-launch/shutdown preparation for
Captain Toad 1.4.2. It is not a verified workaround. Private Gaming Mode captures
identify a native Eden process-list cleanup lock cycle. The owner declined the
[custom-build proposal](docs/eden-native-debugging.md); that investigation is
stopped and no shutdown change is included in this preview. Azahar's dual-screen startup failure also remains
unresolved in the reviewed emulator build.

The [Thor/ARM64 investigation](docs/linux-arm64-standalone-audit.md) records the
Armada setup failure and available upstream packages for the missing consoles.
The native correction is installed in the Thor's existing
`~/Applications/Broomm` copy. Reopen Broomm and retry **Setup** for both Armada
emulators. Native extraction, CLI startup and lifecycle checks pass; physical
dual-screen/controller and end-to-end UI setup verification remain pending.
The implementation is included in v0.1.15; the deferred emulator/title failures
are not resolved by publishing the application package.

Broomm is a native Flutter game launcher in early development for Windows, macOS, Linux, and Android, initially targeting RomM 5.4.0 with macOS/Linux validation first. Its controller-first Home and Store take inspiration from the PS5 interface. Users select a saved server, then a known profile; ROMs are shared while saves/states stay private. Only one game runs at a time.

The default Flutter application connects to RomM 5.4.0, signs in, and opens a console-style Home with **Broomm settings**, **Game Store**, and **Emulator Settings**. The Store downloads games to Home. On **macOS Apple Silicon**, the managed setup pack configures RetroArch, Dolphin, RPCS3, Azahar, Ryubing, melonDS, DuckStation, PCSX2, ARMSX2, PPSSPP, Eden and Astris; supported Home games open controller pairing before play. PCSX2 runs through existing Rosetta. Timestamped BROOMM saves, explicit imports and named backups are available for the documented native formats; see [save history and PS3 ISO support](docs/slotted-saves-and-ps3-iso.md). The earlier six-ROM controller lab is preserved separately.

On **Linux x64**, Emulator Settings includes RetroArch plus Dolphin, RPCS3, Azahar, Ryubing, melonDS, DuckStation, PCSX2, PPSSPP and Eden, with automatically selected bundled recipes. Use the [Linux walkthrough, tested versions and remaining acceptance](docs/linux-standalone.md). The owner reports most systems working well; Eden also has a native Smash launch/pause check. Linux ARM64 managed recipes, individually enumerated physical/cross-device cases and Steam/gamescope acceptance remain separate.

The [Linux setup repairs](docs/linux-setup-repair.md) and [setup/download speed corrections](docs/setup-throughput.md) were committed as `7a1cade`; [all release checks and builds passed](https://github.com/Broomm/broomm/actions/runs/41576682638). **Emulator Settings → Reset all emulators** resets installations/settings while keeping saves, states and pending cloud sync.

**Broomm settings → Application → Install to Launcher** adds this Linux copy to
your user application menu with the regular icon. Keep the full extracted bundle
in its final location first. After installation, close Broomm and reopen it from
Applications. The action uses `$XDG_DATA_HOME/applications` when that environment
value is absolute, otherwise `~/.local/share/applications`, and copies its icon
under the same data home's `icons/hicolor/512x512/apps`. If you move Broomm,
run the action again. It also attempts GNOME Files' custom executable icon;
availability depends on the file-manager metadata service. No game/save or
system-wide configuration changes are involved. For exact output names,
verification limits and optional cleanup, see [launcher and reconnect checks](docs/linux-launcher-and-reconnect.md).

**Broomm settings → Application → Add to Steam** adds this desktop copy with
the approved cover, horizontal grid, hero and transparent logo. Keep the full
bundle in its final folder. Steam must be open, signed in and have local CEF
debugging enabled (8080 or 8081). Repeat the action to refresh the same shortcut
after moving Broomm or to finish interrupted artwork. The action reports phases
and retry guidance; it does not enable debugging or restart Steam. Then close
Broomm normally and open its shortcut from Steam. If the small library icon is
stale, exit Steam normally and reopen it. Native Linux API/readback and repeat
checks pass; visual/controller/Big Picture, macOS Steam and Windows Steam checks
remain pending. See [setup, effects, recovery and cleanup](docs/add-to-steam.md).

The current Linux preview is deployed at
`~/Downloads/Broomm-Linux-steam-preview/bundle/broomm` on the test
machine. Close the older Broomm normally before opening it. Its normal account,
game and progress storage is retained. [Download its archive](build/releases/Broomm-Linux-x64-steam-preview.tar.gz).
All 470 applicable Linux Flutter tests and the release/dependency checks pass.
Earlier native GIO launch and GTK host checks, plus the
native Eden reconnect/normal shutdown check, also passed. A separate
immediate-close app smoke hit a Mesa/Flutter raster crash;
see the [evidence and limits](docs/linux-eden-reconnect.md). GNOME icon appearance,
physical reconnect and Bazzite/Big Picture remain owner acceptance.

Eden now uses XWayland for its own Linux process when an X11 display is available.
This fixes the reproduced Wayland protocol exit after Smash controller
reconnection. The real native default-policy check passes three reconnects and
one/two/one player changes. Use your existing Eden setup; no emulator reinstall
or game redownload is needed. See [diagnosis and controller retest](docs/linux-eden-reconnect.md).



For PSP, set up **PPSSPP** under its platform card and Play a downloaded ISO, CSO v1 or PBP; no BIOS is required. For the additional Switch choice, set up **Eden** or **Astris** (macOS 15+). Successful setup makes the selected emulator the default; a platform with nothing configured has no default. Both use the normal controller-pairing flow and profile-private cloud saves. The [PPSSPP/Eden walkthrough](docs/psp-and-eden-support.md) covers native DLC directories, firmware/keys, cleanup, test commands and the experimental Eden macOS limits. The current [colored support matrix](docs/platform-support-matrix.md) includes both.

For Astris, open **Emulator Settings → Nintendo Switch → Astris → Set up**. It downloads the reviewed ARM64 build; firmware and keys use the same RomM provisioning flow as other Switch emulators. Play uses Broomm's loading/pairing screens and in-game controller menu. Astris keeps its own configuration/account/content records. Android's current milestone adds official APK downloading and connected save/state routes for its nine emulator adapters, including MMJ shared storage and both ARMSX2 channels. Native Android acceptance remains pending; see [setup, limits and recovery](docs/android-installation-and-saves.md).

The earlier settings-overlay macOS build is [Broomm with the settings overlay](build/releases/Broomm-macOS-settings-overlay-preview.zip), also retaining the Android installation/save milestone, Astris and the installed Switch launch fix. It includes the [Linux setup corrections and save-preserving reset](docs/linux-setup-repair.md). It includes the application and precompiled bridges and uses the normal `~/Library/Application Support/Broomm` folder, including when copied to Applications. All thirteen managed emulator frontends and all fifteen RetroArch cores now download through bundled recipes. No companion pack, setup JSON import, checkout or compiler is required. RetroArch uses Broomm/retroarch v0.1.0; its seven previously offline cores now use verified official Libretro builds. Existing installations remain usable until explicit setup. Managed emulator delivery on macOS currently targets Apple Silicon, with Rosetta required for the explicit Intel choices. This preview uses version 0.1.10-dev (1020), with automatic application updates disabled for the development identity. It is ad-hoc signed, not notarized. See [updater recovery and verification](docs/application-updates.md#update-preparation-correction-2026-10-29).

For the installed Switch game's “complete downloadable file manifest” error, replace only the application with this build, then choose the existing profile and **Home → game → Play**. Repeat with the other profile; no redownload or data cleanup is needed. The [launch correction](docs/switch-installed-launch.md) explains receipt reuse, first-import connection requirements and the read-only diagnostic command.

If the installed updater fails immediately after **Verifying application download**,
quit Broomm, unzip this recovery build and replace only `/Applications/broomm.app`.
Reopen that copy. Keep `~/Library/Application Support/Broomm` intact: accounts,
games, emulator settings and progress need no reset. The old updater cannot
install its own fix, so this one manual replacement is required. Subsequent
newer releases use **Broomm settings → Application updates → Check for updates**
or the Home update tile. Removing the downloaded ZIP does not remove app data.

If PCSX2, ARMSX2 or PPSSPP setup previously reported that its files were not the
tested build, replace Broomm with this build and retry **Emulator Settings →
platform → emulator → Set up → Start setup**. No data reset or manual cleanup is
needed. Setup verifies the pinned archive before re-signing and validates the
local macOS signature, rather than requiring signature bytes generated on a
different Mac. Existing installations, settings and progress are preserved.
See [verification, reproduction and host limits](docs/macos-emulator-signing.md).

Launch and idle cloud-save discovery no longer scan Switch ROM contents for a checksum. **Cancel launch** works while preparation is busy. On macOS, Quit/red close/Cmd+Q shows **Closing Broomm** with the current phase; after three seconds, **Quit Broomm now** can leave while retaining unfinished data. If Dart cannot acknowledge Quit, macOS presents its own fallback after five seconds. When an emulator survives a previous launcher, Play or a game's Options offers **Show**, **Close emulator normally** and explicitly confirmed **Force quit emulator** for the verified lock owner. Unknown writers remain protected. Do not delete locks or reset the data folder. See [the recovery walkthrough, evidence and host limits](docs/session-recovery.md).

The separate [RetroArch packaging project](../broomm-retroarch/README.md) publishes frontend packages for macOS Intel/Apple Silicon, Linux x64/ARM64 and Windows x64. Broomm's current Apple Silicon managed integration uses [v0.1.0](https://github.com/Broomm/retroarch/releases/tag/v0.1.0), with pinned archive and full bundle hashes. Other hosts still need their own Broomm core/bridge integration acceptance; a published frontend does not supply those components. See [distribution status](docs/retroarch-distribution.md).

![Broomm application icon](macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png)

The mint infinity icon is included in macOS, Windows, Linux and Android debug,
profile and release builds. See the [artwork source, native resources and rendering command](assets/branding/README.md).

Linux HTTPS downloads now run their network/file work in a background Dart
isolate. The native small-file test improved from 2.26 to 11.85 MB/s; direct LAN
and curl comparisons confirmed the original UI-isolate bottleneck. Install the
current build, queue a game and check sustained speed in Downloads. Accounts,
installed games and progress remain in their existing production storage. See
[measurements, failure recovery and verification](docs/linux-download-throughput.md).

## Linux x64 RetroArch

The first Linux emulator milestone now includes automatic bundled setup,
private configuration, pairing/menu/disconnect and native progress boundaries
for RetroArch. [Linux x64 test build](build/releases/Broomm-Linux-x64-download-speed-CachyOS.tar.gz)
and [macOS build](build/releases/Broomm-macOS-download-speed.zip) include the
current sources. The local Linux package was built on CachyOS; it retains that
host's runtime baseline. Official CI remains Ubuntu 24.04/glibc 2.39.

Close the old Linux Broomm normally, extract the archive and run `bundle/broomm`
from your desktop session. Open **Emulator Settings → RetroArch**, review/start
setup, then play an installed RA game. It uses the existing `~/.config/broomm`
accounts, library and profiles. No JSON import or OS package install is needed.
Private writes require Landlock ABI 3 (normally Linux 6.2+). Native Wayland/Mesen
input, save/state and recovery checks pass; physical controller/Steam/gamescope,
other-core gameplay and standalone Linux emulators remain separate checks.
See [scope, evidence, test commands and cleanup](docs/linux-retroarch.md).

## Run Broomm

The [emulator pause fixes](docs/emulator-pause.md) preserve pauses made inside
each desktop emulator during gameplay. Broomm still pauses for pairing and resumes
when explicitly leaving its menu. Install the
[current macOS build](build/releases/Broomm-macOS-android-standalone-preview.zip),
then check native pause/hotkeys, R3+Select, Resume and controller disconnection.
Configuration and progress stay in production Application Support storage.
The linked verification table distinguishes native checks from pending gameplay
and other-host acceptance; Android keeps its external-app handoff.

Official release builds now check GitHub for Broomm updates. An available release
adds **Update Broomm** as the first Home tile. Activate it with A/Enter or a click
to download, verify, install and restart. **Broomm settings → Application updates**
contains the channel and manual check. Development/PR builds stay manual; the
first packaged release containing this updater can update to subsequent releases.
See the [application update walkthrough and recovery notes](docs/application-updates.md).

The native Nintendo Switch homebrew app lives in the sibling [broomm-nsw project](../broomm-nsw/README.md), with its own requirements, implementation status and build environment. General Broomm decisions, the Flutter application and Switch emulator integration remain here.

Android has APK installation/discovery and connected save adapters. See the
[Android status](docs/android-emulators.md) for each emulator's verification
and content support. **Emulator Settings → Refresh status** refreshes package
observations. **Set up** guides official APK/store installation, first open and
save access. DuckStation links its official Android download page and PPSSPP Gold remains a paid
entitlement. Stable `com.armsx2` and nightly `com.armsx2.nightly` are both
detected; enabled stable wins when both exist. Successful setup makes the
emulator the default for that platform. Play opens the external app using its
Android controls.

On rooted Android, **Game Boy Advance → RetroArch → Set up** provisions mGBA;
**Super Nintendo → RetroArch → Set up** provisions Snes9x independently. Allow
Magisk when asked and complete RetroArch's first open if Setup requests it.
Play and normal Quit need no extra closure confirmation when Broomm can verify
the emulator's exit. SRAM and manual states sync to the selected RomM account;
states require the same frontend/core build. Use **Options → Use existing save
file** to restore a history entry with its matching state. Known profiles can
open after an offline restart and retain pending progress until that same
account reconnects. The two-account Thor checks use builds 1057/1058; see the
[walkthrough, native checks and remaining limits](docs/android-root-access.md#offline-profiles-rooted-states-and-snes--2026-11-07).

The next rooted-core increment adds **Game Boy / Game Boy Color → RetroArch →
Set up** for Gambatte, with separate platform choices, SRAM/RTC and matching
states. Build 1061 passed Crystal SRAM/RTC/state reload and separate GB/GBC
histories for both Thor accounts. Exact acceptance and remaining-core work are recorded in
[the Android core walkthrough](docs/android-retroarch-cores.md).

The next source increment also offers **Atari 2600 / TG16 → RetroArch → Set up**
for Stella and Beetle PCE Fast. Use uncompressed `.a26`/`.bin` and `.pce`
cartridges respectively. Stella syncs states; PCE also syncs raw SRAM. Build
1062 passed Adventure state reload and Neutopia File Cabinet SRAM/state reload
on the Thor. Quit normally and wait for Broomm's synchronization confirmation;
the linked walkthrough records exact builds, hashes and remaining limits.

The next increment adds the same **Set up** flow for Genesis, Master
System and Game Gear with Genesis Plus GX, and 32X with PicoDrive. Their pinned
core downloads, raw SRAM and build-specific states are implemented. Thor build
1069 passed Genesis gameplay/state reload and Master System/Game Gear in-game
save and state reload. Build 1066 verified 32X rendering/menu/state reload;
ordinary 32X SRAM and completed gameplay are not claimed. See the
[scoped results](docs/android-retroarch-sega.json).

Current source also accepts a ZIP containing exactly one supported rooted
cartridge. Broomm validates and extracts it privately without changing the
download, retaining the archive's existing save/state name. Archives and total
expanded content are bounded to 64 MiB, with a 32 MiB cartridge limit. Ambiguous,
unsafe, linked, oversized or corrupt archives fail visibly and retain recovery;
finish that session before retrying. Build 1069 passed ZIP launch and save/state
round trips with Sonic 3, Phantasy Star and Defenders of Oasis on the Thor.

The next source increment adds **Nintendo 64 → RetroArch → Set up** for pinned
Mupen64Plus-Next. Use `.z64/.v64/.n64` cartridges up to 64 MiB or a ZIP containing
exactly one. Save in-game or create a manual state, Quit RetroArch normally, and
wait for Broomm's sync confirmation before switching accounts. Full SRAM and
controller-pak data stay private to the selected profile/game; states require
the same APK/ABI/core build. Existing standalone progress and settings are
restored, and recorded native session files are removed after completion.
Build 1073 verified Super Mario 64 rendering/input, EEPROM-backed audio-preference
sync and manual gameplay-state reload on Thor, preserving earlier progress and
settings. See the [scoped N64 evidence](docs/android-retroarch-n64.json). 64DD and
Transfer Pak media are outside this increment's acceptance.

Current source adds **Nintendo Entertainment System → RetroArch → Set up**
with Mesen 0.9.9 built from retained source `0102910` for all four Android ABIs.
Use `.nes/.unf/.unif` cartridges or one such cartridge in a ZIP. Setup downloads
only Mesen and retains earlier cores. Save in-game or create a manual state,
Quit RetroArch normally and wait for Broomm's sync confirmation. SRAM uses the
existing desktop-compatible raw save contract; states require the matching
APK/ABI/core. Native cartridge/progress limits remain 32 MiB / 256 KiB, with
16 MiB states. FDS disks/firmware and HD packs are outside this increment.
Build 1077 verified Zelda's saved slot, movement and manual-state reload on Thor,
preserving earlier progress/settings. See the [scoped NES evidence](docs/android-retroarch-nes.json)
and [Mesen build/source record](vendor/android/mesen/0.9.9-0102910/README.md).

Current source adds **Atari Jaguar → RetroArch → Set up** for the official pinned
Virtual Jaguar 3.11.0 release. Use a cartridge (`.j64/.jag/.rom/.abs/.cof/.bin/.prg`)
or one such cartridge in a ZIP. Save in-game or create a manual state, Quit
RetroArch normally, then wait for Broomm's synchronization confirmation. Earlier
settings, progress and cores are retained; states require the matching APK/ABI/core.
Build 1080 passed Tempest 2000's EEPROM preference and manual-state round trips,
with earlier progress/settings preserved. Its native Save States menu works with
the reviewed core despite RetroArch's old bundled metadata. Jaguar CD and Memory
Track gameplay remain separate. See the [scope and walkthrough](docs/android-retroarch-cores.md#jaguar-cartridge-source-increment)
and [device evidence](docs/android-retroarch-jaguar.json).

Current source adds **Atari Lynx → RetroArch → Set up** with pinned Beetle Lynx.
Play a raw `.lnx/.lyx/.bll/.o` or safe single-cartridge ZIP. First Play obtains
and verifies the required 512-byte `lynxboot.img` from that platform in RomM;
subsequent Play can reuse the verified profile cache offline. Add exactly one
matching BIOS to RomM if Broomm reports it missing. Create a manual state, Quit
RetroArch normally, wait for sync and verify Load State after relaunch. This
core does not produce ordinary battery saves. Native BIOS/ROM/configuration
files are temporary; private profile progress/cache and recovery remain in
Broomm. Build 1083 passed Crystal Mines II gameplay input, BIOS delivery/cache
reuse, manual state synchronization/reload and native cleanup on the Thor.
Earlier progress/settings remained unchanged. Disconnected-network Lynx play
and other ABI gameplay are not newly verified. See the
[scope and verification](docs/android-retroarch-cores.md#lynx-firmwarestate-source-increment).

Current source adds **Arcade → RetroArch → Set up** with a pinned FBNeo build.
Use a complete matching ZIP ROMset with its original driver filename, such as
`simpsons2p.zip`. Broomm stages the complete archive without extracting chips.
The route accepts up to 128 MiB compressed and 512 MiB expanded, with 128 MiB
entries. Convert 7z sets to ZIP with names preserved; automatic parent/BIOS/CHD
acquisition and special peripherals are not implemented. Native NVRAM/cards
retain their nested filenames; states require matching APK/ABI/core builds.
Quit normally, wait for sync, then verify NVRAM and a manual Load State after
relaunch. Keep private progress/recovery files; temporary native session files
are cleaned after confirmed exit. Build 1087 passed Simpsons gameplay input,
exact NVRAM/manual-state restoration and two-account state separation on the
Thor, preserving earlier progress and standalone settings. Other ABI gameplay,
cross-device play and the full driver catalogue are not newly verified. See the
[scope and verification](docs/android-retroarch-cores.md#finalburn-neo-zipsave-source-increment).

Current source adds **3DO → RetroArch → Set up** with pinned Opera. Play a
self-contained CHD v5, ISO or BIN up to 1 GiB; parent CHDs and multi-file CUE
transport are not connected yet. The core uses its built-in open-source boot
ROM by default. Selected external BIOS/font images are verified from this
platform in RomM and cached privately. Native NVRAM modes/versions and matched
manual states remain private to each profile/game. Quit normally, wait for sync,
then verify the in-game save and Load State after relaunch. Retain private
progress/cache/recovery files; owned native session files are temporary. Build
1090 passed Alone in the Dark's native save and manual-state reload, two-account
separation and normal cleanup on the Thor, preserving all earlier progress and
standalone settings. Selected external BIOS/font use and other ABI gameplay are
not newly verified. See the [scope and walkthrough](docs/android-retroarch-cores.md#opera-self-contained-disc-source-increment)
and [device evidence](docs/android-retroarch-opera.json).

Current source adds **Saturn → RetroArch → Set up** with pinned Beetle Saturn.
Use one self-contained CHD v5 up to 1 GiB; add the canonical `sega_101.bin` and
`mpr-17933.bin` to Saturn's firmware catalogue in RomM. First Play verifies and
caches both privately. Native internal memory, console settings, backup cartridges
and compatible manual states synchronize together. Keep the matching Save Method,
Backup Memory Size and sharing options when restoring existing progress; a mode
mismatch asks for correction while retaining every copy. Quit normally, wait for
sync, then verify both an in-game save and Load State after relaunch. Native disc,
BIOS and session configuration files are temporary; Broomm progress/cache/recovery
remain private. CUE file sets and automatic ROM-cartridge detection remain pending.
Build 1093 passed native System/Cartridge save loads, independent manual-state
reload and two-account separation on the Thor, preserving earlier progress and
standalone settings. Other ABI gameplay and selected special modes remain
separate. See the [scope and walkthrough](docs/android-retroarch-cores.md#beetle-saturn-source-increment)
and [device evidence](docs/android-retroarch-saturn.json).

Current source adds **Dreamcast → RetroArch → Set up** with pinned Flycast.
Use one self-contained, parent-free CHD v5 up to 2 GiB. Optional canonical 2 MiB
`dc_boot.bin` can be supplied through this platform's RomM firmware catalogue.
If none is configured, Flycast uses its built-in HLE BIOS; games needing a real
BIOS still require that file. Failed discovery and damaged known firmware block
Play and retain existing files. A successfully confirmed HLE choice is retained
for offline Play, just like a verified boot image; a failed or cancelled lookup
cannot establish that choice. Broomm
isolates all eight VMU ports per profile/game, retains a separate local console
identity per profile, and keeps other core-option changes between sessions.
The pinned core reads legacy content-name cards and replaces their names with
its native disc ID. Broomm accepts only one new, same-port destination under
the selected game's private boundary, retaining the legacy input in recovery;
competing destinations or missing established cards/states still block sync.
Quit normally and wait for sync, then verify native game saves and Load State
independently. Remove clears private Flycast preferences while retaining Broomm
progress, console identities and recovery. Keep All VMUs / linked storage settings
as supplied; changing them during play blocks sync and preserves game/fallback
copies for manual recovery. CUE/GDI/M3U/CDI media and packaged Thor acceptance
remain pending. See the [scope and walkthrough](docs/android-retroarch-cores.md#flycast-source-increment).

For a new ARMSX2 installation, choose **Emulator Settings → PlayStation 2 →
ARMSX2 → Set up → Install** while connected to RomM. Broomm prepares the
shared folder and the PS2 BIOS before opening Android’s installer. On a
rooted device, open ARMSX2 and choose **Internal storage → Broomm → ARMSX2**
as the App Data Folder and **Broomm BIOS** inside it as the import folder.
Finish the wizard, quit ARMSX2, and return to Broomm so it can verify the
folder. Android’s picker is available for devices without root, custom
locations, and emulator builds that need a folder grant. The
[per-app checklist](docs/android-installation-and-saves.md#connect-once-use-every-broomm-profile)
has exact settings, prerequisites and limits. A folder connection serves all
Broomm profiles. Missing setup leads to Emulator Settings before Play.

If a shared ARMSX2 session is interrupted during save capture, close ARMSX2 and
use **Finish previous game session** after updating Broomm. Keep the existing
app data, folder grant and cards in place until the session finishes.

On rooted Android, **Emulator Settings → Nintendo Switch → Eden → Set up**
can provision missing Switch firmware, `prod.keys` and `title.keys` from
the active profile’s RomM firmware catalogue. Open and close Eden once
first so it can initialize its app-owned storage. An existing reviewed
ARMSX2 installation using its default app-owned storage can also import a
missing `bios.bin` from RomM. After playing, choose **Close Game**
in ARMSX2 and finish sync in Broomm to capture the two whole memory cards
and matching native states. See the [ARMSX2 setup and recovery walkthrough](docs/android-armsx2-root.md).

For MMJ use **Internal storage/citra-emu** and confirm it actually uses shared storage; private Storage Access builds are unsupported. Broomm preserves standalone progress, swaps the active profile/game's saves for play, and restores the original afterward. On return choose **Finished? Sync progress** only after saving/closing the emulator; **Not finished** keeps the session active. Saves use timestamped BROOMM history and native extensions, with imports/backups in the game's Options menu. After interruption use **Finish previous game session**; **Reconnect original save folder** handles revoked grants, and **Keep emulator folder unchanged · Finish** retains copies when normal recovery cannot complete. States have separate physical/build groups; Eden has no states. Android game update and DLC installation remain separate, with no additional Wii update integration planned. See [effects, offline behavior and cleanup](docs/android-installation-and-saves.md#recovery-effects-and-cleanup).

Verify the Android workflow and compile its native sources:

```sh
devbox run -- flutter --suppress-analytics test --no-pub test/android_apk_download_test.dart test/android_folder_sync_test.dart test/android_emulators_test.dart test/mmj_shared_saves_test.dart
devbox --config tool/android run check
```

The second command uses a pinned, separate Devbox Kotlin/JVM environment and hash-pinned API artifacts in `.tool-cache/research/android`. Its `bridge.jar` output is **not an APK**. The owner accepted packaged setup/removal on the Thor with build 1054. See the [rooted GBA walkthrough](docs/android-root-access.md) and [device reliability results and remaining limits](docs/android-root-reliability.md). Remove that cache and `tool/android/.devbox` to clean the compile-only tooling. Android game deletion keeps Broomm save roots/recovery. Uninstalling Broomm or clearing its Android app data also removes those private roots: sync/export progress first.

From this checkout, with Devbox and the already provisioned Xcode host:

```sh
devbox run app-run
# Or build the native bundle:
devbox run app-build
# build/macos/Build/Products/Debug/broomm.app
devbox run app-check
```

1. Select **Server address**, enter your RomM URL (for the supplied instance, `https://romm.docubi.casa`), then **Continue**. Click/touch a field to type directly. Tab/arrows focus a read-only field; **Enter** starts typing and **Escape** stops editing while keeping that field focused for navigation. Controller A opens the virtual keyboard; its Done/Cancel restores navigation focus. You can switch input devices at any time. HTTPS certificates are verified. HTTP requires an explicit choice on the server form; credentials are unencrypted on HTTP.
2. Choose **Add profile**, enter the account's username/password and **Sign in**. A client token or eight-character RomM API key pairing code (letters and numbers) is also supported; lowercase and hyphen-separated codes are accepted. Token permissions need `me.read`, `roms.read`, `platforms.read` and `assets.read`, plus `assets.write` for cloud saves and `firmware.read` for automatic PS3 firmware retrieval. Broomm remembers a refresh/client token in the system secure store, separately for each server/account. On later starts, select the saved server and profile to continue without another password while the credential is accepted. Passwords are never saved. Accounts must already exist in RomM.
3. Move left/right between Home tiles and press A to open one. D-pad/left stick moves focus; B/Esc goes back; controller X opens Store search with the virtual keyboard. The controller keyboard supports letters, Shift, symbols, spaces, backspace and Done. Physical arrows move the caret only while editing; Escape returns them to navigation. Tab moves between controls.
4. Open **Game Store**, search/filter and choose **Download game** (choose a release if grouped). Downloads queue with a configurable concurrency limit. Mapped artwork pickers appear immediately while transfer continues, with image dimensions. **Downloads**, above the Home rail, shows active, queued and failed entries, with cancel/retry/remove. Completed games appear on Home. Closing Broomm cancels the active transfer and preserves unfinished queue records for explicit retry. Base-game downloading changes no remote ROM/save content; gameplay and explicit save actions use the cloud-save contract below.
5. Open **Broomm settings** to change reduced motion, artwork display or games per page. Settings save immediately. **Switch profile** or the footer profile button retains remembered sign-ins. **Sign out on this device** removes the current profile's local credential; its server, profile, ROMs and progress remain. This does not revoke the token in RomM. An unavailable/locked secure store produces a visible error; successful login can continue for that session without saving a plaintext fallback.
6. Open **Emulator Settings**. Every RomM platform has a section, including unsupported platforms. Select a card's **Set up**/**Verify setup**, review the expansion in that card, then **Start setup**. Arrow/controller down visits card actions and the expanded confirmation before the next card. A supported platform always has an effective default for Home Play; **Set as default** selects another configured choice when available, including the two PS2 and PS3 choices. All twelve frontends and all fifteen RetroArch cores download their reviewed archives automatically. **Cancel setup** preserves existing installations and progress. For RetroArch, use the card's normal setup action; no external files or JSON import are needed. Already installed cores stay usable until setup; an explicit setup installs the new reviewed core versions alongside retained old files. Profile settings and ordinary saves remain shared across that upgrade, while incompatible states have separate local build-specific folders. Missing BIOS/firmware/keys still come from the existing RomM workflow before play. Optional offline/custom imports remain for users who choose them. See [delivery recipes and prerequisites](docs/managed-setup-downloads.md).
7. Select a supported downloaded game on Home and choose **Play**. Missing emulator/resources lead to setup. Choose an entry file if the download has several. An explicit loading screen stays visible until native input/pause is ready. **L1+R1** joins; test buttons in the live diagram. **L3+R1** swaps both face pairs, **L1+R1** cycles Wii types after joining, **L3+R2** toggles gyro, hold **Select** removes a player, hold **Start** starts/resumes. Pointer/keyboard can use the visible controls. **R3+Select** opens the paused menu; its Controller pairing screen applies changes live. Disconnecting an assigned controller opens pairing. Close the emulator normally to return Home. A shutdown error retains the writer lock and progress; close the native window normally before another launch. PS3's first shader/PPU compilation can take several minutes.
8. The local fixtures remain in **Broomm settings → Open local controller test games**. Press B/Esc from that lab's game list to return. Its original prototype progress stays separate from the new server/account profiles. Server/profile changes are blocked while a Home game is active.
9. To uninstall a configured emulator, open its card and choose **Remove → Remove emulator**. Confirmation explains the shared effect (Dolphin serves both GameCube and Wii). Broomm removes only its managed app/core/installation resources; all profile settings, saves/states, source bundles and downloaded ROMs remain. Removal is unavailable during gameplay. If interrupted after withdrawal, **Finish removal** resumes cleanup; set up the emulator again to play. No remote file is deleted.

Development builds store metadata/preferences in `broomm-data/accounts.json`, under `settings.lock`; logs rotate at 1 MiB with ten retained segments. ROMs/receipts are in `broomm-data/library/<server-id>/<rom-id>/`, protected by `library/downloads.lock`; folder structure stays under `content/`. Managed releases are in `broomm-data/emulators/`; profile-private configuration, saves, states and console data are in `broomm-data/profiles/<profile-id>/emulators/`. Shared `session.lock` and emulator-owned `writer.lock` enforce one game across app instances and exclude setup. These files are ignored. Save sync appends timestamped versions to the current account/game's `BROOMM` slot, with local recovery in `cloud-saves/`; see the walkthrough below. `prototype-data/` remains independent. Never delete live lock files. Removing `broomm-data/` after all writers close deletes downloaded ROMs, managed copies, account metadata and every profile's local progress; keep the whole directory to preserve them.

Packaged builds without the development root use macOS Application Support, Linux XDG config, Windows APPDATA, or Android app-private files. `BROOMM_DATA_ROOT` can select a root at build time. Linux launcher navigation requires access to gamepad evdev devices; Steam key mapping remains an alternative. Native Linux/Steam, Windows and Android checks are pending. See [implementation, sources and verified limits](docs/romm-application.md).

On 27 October 2026, the owner requested removal of this checkout's old development data. Its `broomm-data/`, `prototype-data/`, supplied `roms/`, disposable emulator/research fixtures, tool caches and obsolete build outputs were deleted after checking for active writers. The installed application's `~/Library/Application Support/Broomm` data and shared Keychain credentials were preserved. The latest macOS ZIP linked above remains available. Historical native-test records remain in `docs/`; their ignored local fixtures must be provisioned again before repeating those checks. Running the development launcher again creates fresh development data.

Remembered sign-ins use macOS Keychain, Windows Credential Manager, Linux Secret Service, or Android Keystore-encrypted private files. Linux requires an available unlocked Secret Service provider in the session, including Steam Gaming Mode. Windows currently enforces Credential Manager's native blob limit; oversized credentials stay session-only with a warning. `authentication-locks/` contains only nonsecret coordination files. Use device sign-out before intentionally discarding account metadata; deleting a data directory does not clear OS credential-store entries. See [Argosy research, storage choices and verification](docs/remembered-signins-and-platform-settings.md).

On an ARM64 Linux build that includes the bundled ARM64 recipe, confirm
`uname -m` reports `aarch64`, then set up RetroArch from a platform card such
as Nintendo Entertainment System or Super Nintendo. The first setup downloads
the shared frontend and the selected core. Subsequent platform setup reuses
the frontend. No JSON import is needed. The recipe uses the published frontend
that targets glibc 2.39 and the existing Linux installer requires Landlock ABI
3. On Linux ARM64, **Emulator Settings** also offers **melonDS (Armada)** under
Nintendo DS and **Azahar (Armada)** under Nintendo 3DS. Set up either card
normally and launch a game from Home in Gaming Mode. Check that the upper
panel shows the top game view and the lower panel accepts touch. Open the
settings overlay with **R3 + Select**, resume with **Start**, then close the
game and verify Armada regains the bottom panel. See the
[dual-screen integration notes](docs/linux-standalone.md#ayn-thor-dual-screen-feasibility).

### Desktop fullscreen check

For a local x64 Linux build, use the existing Linux Devbox setup and
Clang 18 host from the project root. Keep the resulting bundle together
and point the Steam shortcut at `build/linux/x64/release/bundle/broomm`.

```sh
export TARGET_PLATFORM=linux
bash tool/ci/run.sh flutter pub get --enforce-lockfile
bash tool/ci/run.sh dart tool/prepare_webrtc.dart
bash tool/ci/run.sh bash tool/ci/build_linux.sh --release --no-pub --target-platform linux-x64
```

1. In Steam Gaming Mode, launch the updated Linux bundle through its Steam
   shortcut. Broomm should fill the Game Mode display without a title bar.
   For a useful resolution check, use a shortcut resolution above 1280×720.
   Broomm uses the virtual display Steam exposes to the app. A lower Steam
   resolution limit can still produce a scaled image.
2. Pick a game whose emulator normally starts windowed. Choose **Play** and
   finish pairing. The game should fill the screen. Press **R3 + Select**,
   resume with **Start**, then use **Close game** and check that Broomm
   returns fullscreen.
3. On a normal desktop, start Broomm windowed. Enter fullscreen with the
   window manager or the green macOS window control and launch the same game.
   Exit the game, take Broomm out of fullscreen, then play again. The second
   launch should follow the emulator's normal behavior. Maximizing alone
   should have the same effect as staying windowed.

**Open emulator** remains a settings action. Remote screen sessions with
two windows in melonDS, Azahar or Cemu keep their capture layout. Android
handoff is unchanged. These checks require a configured emulator and game
and use the ordinary save and sync flow. No Steam launch arguments or
permanent Broomm fullscreen setting need to be removed afterward.

On Linux, Broomm remembers RomM credentials and SteamGridDB keys in owner-only, unencrypted files under `private-credentials` in its data directory. After upgrading from a keyring-based build, select your existing server and profile and sign in once. Quit Broomm without using **Sign out on this device**, then relaunch and select the same profile to verify restore. **Broomm settings → Application → Use system keyring** switches stores after a restart. Each store keeps separate credentials. Sign out from the corresponding store to remove its saved sign-in.

If you opted into the keyring on KDE-based Bazzite and Broomm signs in but cannot remember the account, open KDE Wallet Manager in Desktop Mode. Create a password-protected `kdewallet` if there is no wallet, or unlock your existing default wallet. Sign in to Broomm again to save the RomM credential. After returning to Gaming Mode, select the same profile to verify restore. Automatic desktop login can leave the wallet locked, so check its state again after a reboot or session switch. [KDE Wallet handbook](https://docs.kde.org/stable_kf6/en/kwalletmanager/kwalletmanager/)

To test the settings overlay preview on the ROG Ally X, close the installed
Broomm session and temporarily point the Steam shortcut's **Target** at
`/home/ptrschneider/Downloads/Broomm-settings-overlay-preview/broomm` and
**Start In** at that preview directory. In Gaming Mode, launch a game, press
**R3 + Select**, move with the D-pad, select with A, and tap Start to resume.
Open the overlay again and select **Close game** to return to Broomm after
shutdown and progress handling. Restore the shortcut's original fields after
testing. [Linux preview archive](build/releases/Broomm-Linux-x64-settings-overlay-preview.tar.gz)

## PlayStation / PlayStation 2

Set up **DuckStation** under PlayStation, or **ARMSX2 / PCSX2** under PlayStation 2. For automatic BIOS installation, add `bios.bin` to the matching RomM platform's BIOS/firmware catalogue: a raw 512 KiB PS1 BIOS or 4 MiB PS2 BIOS, then rescan. The supplied account already has both. Broomm verifies and copies the missing BIOS into this profile on first Play. Existing firmware and rendering preferences are retained. PCSX2 on Apple Silicon needs Rosetta already installed.

Launch, join with **L1+R1**, hold **Start**, and use **R3+Select** for paused pairing/remapping. Both systems expose two controller ports. Quit normally to flush native memory cards and synchronize the `BROOMM` slot. PS1 uses `.mcd`; PS2 uses `.ps2`; multi-card exports use ZIP. The PS2 alternatives share this profile/game's ordinary cards, while settings and exact-build states remain separate. Use **Set as default** to switch engines and **Open emulator** for private native settings. Individual-game exports such as `.psv`/`.psu` and headered cards need conversion before import.

See [formats, pinned builds, test commands, paths and cleanup](docs/playstation-support.md) and the [current support matrix](docs/platform-support-matrix.md). The new release is `build/releases/Broomm-macOS-arm64-playstation.zip`; it contains Broomm and its precompiled bridges, with no emulator/BIOS/ROM payload. Keep `broomm-data/` to preserve progress. Disposable native test installations live in `.tool-cache/research/playstation/native-*` and may be removed only after their processes exit.

## Run the controller prototype

From this checkout, with Devbox and the already provisioned Xcode host:

```sh
devbox run prototype-prepare
devbox run prototype-run
```

Preparation is explicit and local. It clones the five already prepared emulator fixtures under `experiments/injection/sessions/` into `prototype-data/`, copies the existing Snes9x core, and builds two C bridges. It reuses the firmware/keys already supplied for the research; it downloads no games, emulators, firmware or OS dependencies. Existing prototype data is retained on subsequent preparation. The running app does not need compilers. Run preparation with all prototype games closed.

1. Choose a ROM using D-pad up/down or keyboard up/down and A/Enter, or click a game. The list stops at its ends and scrolls the selected game into view. All six provided games are listed, including Wii Brawl. An explicit **Loading <emulator>…** screen stays visible until the game, controller discovery and native pause are ready. No player slots or device chips appear during loading. **Cancel launch** (or Esc) requests normal shutdown after the process starts; Azahar finishes startup before safely closing.
2. Connect controllers over USB or pair them with macOS Bluetooth first. Press **L1 + R1** (Xbox LB + RB / Nintendo L + R) to join, or click its detected-controller chip. Initially only a centered Player 1 card appears. Each join reveals that player's live tester and one next join card, up to the fixture's limit: 3DS one, SNES two, others four.
3. Press buttons and move sticks/triggers to illuminate the **target console's controller**, including PS3 symbols, the GameCube layout, SNES, 3DS and Switch Pro. Broomm guesses face orientation from SDL controller family, with a name fallback. Press **L3 + R1** to swap **both A/B and X/Y**, independently of controller type. Release both chord buttons between changes. **L3 + R2** toggles that player's gyro in pairing or during gameplay; accelerometer input stays enabled. The gyro icon shows the selected state. Short Start/Select presses and the D-pad only test input: **hold Select/Back for one second** to remove that controller, or **hold Start for one second** to apply and play, then release all controller buttons. The progress bars show the holds. Mouse controls still allow reordering, changing layout and removal. Keyboard arrows/Tab select a visible control and **Enter activates that control**; select **Apply & play** to start and **Cancel game** to stop.
4. While playing, press **R3 + Select/Back** together on a paired controller. Input is blocked and the **Settings overlay** opens over the paused emulator. Switching to another app during gameplay also pauses the game on desktops that report the foreground window. **Resume** is selected first. Press A or click it to continue with the same controllers. Move down to **Controller pairing** or **Close game** with the D-pad or left stick, then press A to select. Press Start once or Esc to resume directly from the settings overlay. **Close game** runs normal game shutdown and progress sync. Inside controller pairing, hold Start to apply and play. The same pairing screen applies changes without restarting. For Wii, the four illustrated choices are **Upright Remote, Classic Controller, Remote + Nunchuk, and Horizontal Remote**. One large tester shows the active type, with all four small illustrated choices below. **L1 + R1 after joining cycles Wii types**; clicking a type also keeps the current face orientation. With gyro pointing off or unavailable, the right stick supplies relative IR pointing for upright Remote and Remote + Nunchuk (horizontal Remote also has stick pointing). R3 recenters the pointer. R1 supplies shake for Remote modes; Nunchuk uses the left stick, L1 for C and left trigger for Z. Classic uses both sticks and its own buttons, without duplicate Remote bindings. Source accelerometer input drives the Remote, and enabled gyro plus accelerometer enable Dolphin gyro pointing instead of the vertical modes' stick pointer; **R3 alone recenters the pointer**. The controller card shows motion bars only while gyro is active and readable, plus missing/failed sensor status. Classic does not consume Remote motion. A separate Nunchuk motion source and the MotionPlus extension remain unimplemented.
5. Disconnect a paired controller. The game pauses and pairing opens automatically. Reconnect and explicitly join again, or continue with another joined controller. Unpaired-device removal does not interrupt play.
6. Use **Cancel game** in pairing or close the emulator normally to return to the list. An emulator failure also returns to the list with its exit status. Closing/quitting Broomm requests normal emulator shutdown first; if it remains open, the app retains ownership and explains how to close it. It never forcibly terminates owner gameplay.

Broomm keeps its normal macOS title bar and your chosen window size throughout this flow. It no longer resizes itself to match emulator windows. Dolphin's emulated GameCube sockets now follow the applied pairing: two paired players connect two pads, and changes apply during the session. If bridge snapshots stop after discovery, Broomm returns to pairing after five seconds, marks pause as unconfirmed and retains the live writer's ownership/data. Close the emulator normally if it cannot recover.

The emulator starts behind the loading screen to inspect its own SDL runtime. Pairing appears only after controller discovery and native pause are confirmed; gameplay input stays gated. The overlay is a separate Broomm Flutter window placed over the game, rather than GPU present-hook rendering. Physical pads, actual player behavior, fullscreen Spaces and focus still require owner acceptance. Steam/gamescope compatibility is also unverified; the [preliminary compositor review](docs/research/controllers-and-overlays.md#steam-big-picture-and-gamescope-preliminary-window-review) explains why ordinary separate-window stacking needs its own native test. Mouse/keyboard fallback remains available. SDL devices without a gamepad mapping, rumble and Steam/Linux handling remain outside this first prototype. Motion uses the emulator runtime's SDL accelerometer/gyro support: Dolphin Remote, RPCS3 Sixaxis, Azahar 3DS motion and Ryubing gamepad motion. No extra service or dependency is required. A controller/driver that exposes no sensors keeps ordinary button/stick support. Steam Input may hide the underlying sensors; this build does not bypass it. Other hosts, split Joy-Con sensor variants and motion feel/calibration need native/owner verification.

Each emulator has persistent settings, saves/states, firmware and caches under `prototype-data/<emulator>/`; there is one local prototype profile. ROMs stay in `roms/` and are write-protected in child sessions, as are original PGCS/Teddy resources and normal user configuration roots. No RomM synchronization runs. Do not delete `prototype-data/` if you want to retain progress; removing a build or rebuilding the app does not remove it. Never remove `session.lock` or `writer.lock` while any Broomm/emulator process is alive: they are stable lock inodes, not stale-marker files. After all games exit, transient `bridge-status.json`, `bridge-command.txt` and logs may be removed; retain save/user/portable directories. Failed provisioning staging directories are retained for inspection.

```sh
devbox run prototype-check       # static analysis and Flutter tests
devbox run prototype-check-macos # native window/foreground regressions (Xcode)
devbox run prototype-build       # build/macos/Build/Products/Debug/broomm.app
devbox run prototype-smoke       # six real ROMs, synthetic SDL test sources
devbox run -- dart tool/smoke_wii.dart # eight Wii variants + mixed Nunchuk/Classic players
devbox run -- dart tool/smoke_motion.dart # four real ROMs, synthetic motion routing/failure checks
devbox run -- dart tool/check_motion_hardware.dart # Brawl, connected motion pads, five-second observation
devbox run -- flutter test tool/smoke_gyro_live_test.dart # real Brawl + Dart model, live gyro hotkey/pointer fallback
devbox run -- flutter test tool/smoke_startup_test.dart # six-ROM startup gate, immediate close and early cancellation
```

The smoke suite is separate from interactive play, holds the same session locks, and never enables test sources in the Flutter app. It checks native pause/resume, live routing and both face-button swaps, R3+Select, held-confirmation input neutrality, paired-device detach, the emulator-owned writer lock and graceful exit. Evidence is written to `prototype-data/smoke-results.json`, `prototype-data/wii-results.json`, `prototype-data/motion-results.json` and `prototype-data/motion-hardware.json` and `prototype-data/gyro-live-results.json`; per-emulator `broomm.log` and `bridge.log` provide details. The [original prototype snapshot](docs/research/prototype-validation.json) preserves the first six-ROM run; the [reliability follow-up](docs/research/prototype-reliability.md) records the owner's failures, fixes and current regression results separately. The [tester/Wii follow-up](docs/research/controller-pairing-testers.md) records the new controls, native reload/readback and the Azahar callback correction. The [motion follow-up](docs/research/controller-motion.md) distinguishes real getter consumption, Azahar event delivery and the two physical Switch Pro sensor observations. The hardware check requires connected, SDL-visible motion controllers and briefly resumes Brawl with those sources; it closes normally and retains private game data. The live gyro check exercises the real Dart model and reads Dolphin's raw pointer controls in the same Brawl process for both vertical modes and a source without gyro. In-game gyro changes briefly pause, apply and resume after the chord is released. Neither native raw input readback nor the hardware observation establishes owner pointing feel or visual acceptance. Source/build details are in [native/README.md](native/README.md). The development build is tied to this checkout's local fixture manifest; it is not a standalone installer.

Targeted regressions use the same prepared games and one reused session supervisor:

```sh
devbox run -- dart tool/smoke_prototype.dart smw --preconnected --repeat=3
devbox run -- dart tool/smoke_prototype.dart 3dworld --focus-broomm --repeat=3
devbox run -- dart tool/smoke_prototype.dart 3dworld --close-game-window --repeat=2
devbox run -- dart tool/smoke_prototype.dart melee --bridge-outage
```

The focus check opens the built Broomm app and verifies the emulator actually lost focus before allowing resume. Run these commands with interactive games closed. The outage fixture suppresses status publication, then restores it; it never kills or suspends an emulator. The pinned Ryubing/macOS SDL2.30 workaround disables that child process's GCController backend while retaining HIDAPI/IOKit. Two connected Switch Pro controllers remain discoverable; MFi-only controllers need separate acceptance with this workaround. macOS Broomm uses the existing Skia Metal renderer to avoid the observed Flutter 3.47 Impeller foreground/resize crash. No SDK or emulator update is performed.

The [earlier injection validation](docs/research/injection-validation.md) preserves the original five-emulator findings separately.

The [responsiveness/loading follow-up](docs/research/pairing-responsiveness.md) records the measured UI/logging work and readiness boundary. Motion bars appear only with active, readable gyro on a target that uses motion; gyro-off still routes acceleration and shows applicable stick-pointer guidance. Session output is decoded/written on an in-process Dart worker with bounded batching/backlog and rotating logs, so emulator output does not perform synchronous file writes on the Flutter UI isolate. Logging errors remain visible and do not release a game's writer lock. Startup test results are in `prototype-data/startup-results.json` and `prototype-data/azahar-startup-close-results.json`. These checks suppress host presentation and use synthetic sources; physical responsiveness and Steam/gamescope remain owner/native acceptance.

## Read the documentation

The latest Windows test correction is the [Android provider fixture follow-up](docs/github-releases.md#android-provider-fixture-corrections--2026-10-30), covering drive-letter/UNC document paths and Astris package assertions. Its reproduction commands and evidence distinguish local checks from native Windows CI.

For CI failures and local reproduction, see the [latest hosted-run follow-up](docs/github-releases.md#sixth-hosted-ci-follow-up--2026-10-26). Linux ARM64 now compiles and links; the remaining packaging failure came from checking the launcher before preparing its engine's SDK search paths. The correction prepares all binaries before auditing dependencies, with native regressions scheduled on both Linux architectures. Local checks inspect actual x64/ARM64 engines on macOS; native Linux loader checks still require CI. The supplied macOS native test command succeeds; its result upload fails on GitHub artifact-storage DNS and needs a rerun. Android signing already built successfully according to the owner; device acceptance remains separate.

| Document | Purpose |
| --- | --- |
| [Application updates](docs/application-updates.md) | GitHub checks, first Home tile, verified installation, restart, recovery and platform validation |
| [PROJECT.md](PROJECT.md) | Product requirements, user journeys, and deferred scope |
| [AGENTS.md](AGENTS.md) | Engineering practices adapted from PGCS |
| [IMPLEMENTATION.md](IMPLEMENTATION.md) | Staged work, acceptance gates, and current status |
| [Architecture](docs/architecture.md) | Proposed boundaries, profile isolation, installation, and save lifecycle |
| [Confirmed decisions](docs/decisions.md) | Owner-approved scope and constraints |
| [Server/profile flow](docs/profiles-and-servers.md) | Teddy audit, server-first selection, activation and focus behavior |
| [Emulator support](docs/emulator-support.md) | Initial PGCS-derived roster and user-initiated setup JSON installs/updates |
| [PGCS reference audit](docs/pgcs-reuse.md) | Inspected behavior and emulator knowledge; no PGCS application-code reuse |
| [Controllers and overlays](docs/research/controllers-and-overlays.md) | In-process input routing, Steam Input, injection, and overlay feasibility |
| [Injection validation](docs/research/injection-validation.md) | Executed controller, pause and native UI experiments in five macOS emulators |
| [Controller motion](docs/research/controller-motion.md) | Motion routing, physical sensor evidence, independent pairing controls and verification limits |
| [Prototype reliability](docs/research/prototype-reliability.md) | Owner-reported failures, targeted fixes, regression evidence and remaining verification |
| [Probe walkthrough](experiments/injection/README.md) | Build, isolated ROM tests, policy controls, logs and cleanup |
| [RomM and future integrations](docs/research/romm-and-future-integrations.md) | API compatibility, save sync, PC games/Proton, and deferred RetroAchievements |
| [RomM API snapshot](docs/reference/README.md) | Live 5.4.0 schema and read-only proxy verification |
| [Development environment](docs/development.md) | Devbox policy, native SDK constraints, and verification strategy |
| [Remembered sign-ins and platform settings](docs/remembered-signins-and-platform-settings.md) | Argosy research, secure-store tradeoffs, Enter/Escape editing, platform defaults, inline setup and managed removal |
| [Home artwork and deletion](docs/home-artwork-and-deletion.md) | Sequential SteamGridDB pickers, layered backgrounds, title options, safe local deletion and macOS build evidence |
| [Catalogue and Home refresh](docs/catalogue-and-home-refresh.md) | Grouped ROM versions, logo selection, larger Home icons, footer controls and timed notification cards |
| [3DS updates and DLC](docs/3ds-updates-and-dlc.md) | Automatic CIA import, existing-game checks, private deployment, repair and progress-preserving removal |
| [Navigation and motion](docs/navigation-and-motion.md) | Shared focus reveal, Home/header chains, lazy catalogue navigation, modal/text reading, screen motion and verification limits |
| [Remaining details](docs/open-questions.md) | Specific implementation details left after the initial answers |

Start with PROJECT.md and the profile flow, then the research documents. The initial questionnaire is resolved in the decision record. Designs marked **proposed** remain implementation proposals; the documents do not claim working platform support.

## Development

GitHub builds follow Teddy's **`version.txt` + automatic tags** policy. PRs against
`main`/`develop` build macOS universal, Windows x64, Linux x64/ARM64 and Android
universal packages; successful branch pushes publish stable/candidate releases
only after checks and every build pass. Configure the four Android signing
secrets before publishing. See [workflow setup, version examples, commands and
current native limits](docs/github-releases.md). Hosted failures have been corrected
locally; a complete successful hosted matrix remains required.

Project workflows are Dart within Flutter; no PGCS code or Go helpers. Optional C injection bridges may ship precompiled on desktop. Android uses ordinary external emulator app handoff without input injection or overlays. Desktop configuration always stays Broomm-local, even for system-selected executables, and emulator updates are manual/setup-file initiated.

All project dependencies must be managed through Devbox/project tooling. Pre-provisioned Xcode/Apple SDK and Windows native toolchain hosts are approved; no new OS dependencies are installed by bootstrap. See [development constraints](docs/development.md).

Research and owner decisions recorded on **2026-10-16**. PGCS and Teddy source trees remain read-only; no application code is imported. Emulator bundles and supplied firmware were copied into ignored, private experiment directories for the authorized ROM tests. The owner's RomM public schema was retrieved through the supplied HTTP proxy and reports 5.4.0; authenticated integration checks remain unexecuted.

## Verify managed setup and Home play

For Home artwork, configure **Broomm settings → SteamGridDB API key** with a key from [SteamGridDB API preferences](https://www.steamgriddb.com/profile/preferences/api). It is stored securely per RomM profile, independently of the RomM sign-in. Broomm does not retrieve your server's private SteamGridDB key. A missing key can also be configured from the first artwork popup; artwork remains optional.

The Store groups related releases using RomM's metadata, including search, platform filters and recent picks. Open a game and choose **Download game**; if it has several versions, select a filename-tagged release in **Choose a version** using D-pad/arrows and A/Enter or a pointer. Only that ROM is downloaded. Already downloaded versions are marked; **Download another version** remains available in their details. Identical display names alone do not merge unrelated games, and no RomM metadata is changed.

Downloading a game with an `sgdb_id` mapping opens **Choose a square icon**, **Choose a background**, then **Choose a logo**. These galleries contain square PNG grids, heroes, and static PNG/WebP logos respectively. Use arrows/D-pad and A/Enter or click an image. Previous/Next page keeps each gallery bounded. **Keep current…** advances without replacing that asset. Cancelling the first popup ends selection; cancelling a later step retains earlier choices and the other saved images. Missing images and failed requests keep the game and its fallback artwork. Chosen art is stored locally and shared with that downloaded game across profiles on the same server. The hero covers the top 75% of Home, preserves its aspect ratio and fades into Broomm's existing background. The selected logo can appear with the Home actions. The platform badge and typed title appear to the right of the selected tile, with room to wrap below on narrower displays. Existing games can add a logo through Select Artwork without redownloading.

The Home rail shows Game Store followed by installed games, with the most recent
download or play first. The enlarged selected game shows its platform and title.
Use Up for the system shortcut row or Down for Play and Options. Up from the
footer restores the last content focus. The profile and conditional offline
retry sit at the bottom right. Transient notification cards appear at the top
left without taking focus or page space. Ongoing transfers and their controls
are available in Downloads.

On Home, select/hover a title and press **Select / View / Back** on the controller to open **Select Artwork**, **Download Updates and DLC** (3DS and PS3) and **Delete**. Keyboard uses the context-menu key or Shift+F10; pointer uses right-click or **Options**, and touch can long-press. Select Artwork refreshes the RomM mapping and repeats the artwork pickers. **Delete → Delete game** removes the shared downloaded files, artwork and its owned installed updates/DLC from this device, **keeping saves and save states**. Add-ons still used by another installed version are retained. No RomM file or emulator application is deleted. A live Broomm game blocks deletion, including from another process. A pending deletion shows **Finish deleting**; choose Delete again to complete it before redownloading.

New artwork lives under `home-artwork/<server-id>/<rom-id>/artwork/choice-*/` (older artwork in library entries remains readable), with `artwork.json` selecting the immutable files and retaining artist credits. Durable `.deleting-<rom-id>.json` checkpoints stay outside the cleanup folder so partial deletion remains recoverable after its inner receipt is gone. Do not remove active lock files or use emulator/profile folders as game-uninstall cleanup. Source bundles and all profile progress remain outside this operation. See [artwork/deletion evidence and limits](docs/home-artwork-and-deletion.md).

For the macOS release-mode build, use:

```sh
devbox run -- bash tool/build_app.sh --release
# build/macos/Build/Products/Release/broomm.app
```

For the current ad hoc development archive, refresh the outer app seal after an incremental build copies native resources, then verify the complete bundle:

```sh
codesign --force --sign - --preserve-metadata=identifier,entitlements,flags,runtime build/macos/Build/Products/Release/broomm.app
codesign --verify --deep --strict build/macos/Build/Products/Release/broomm.app
```

The [current macOS preview](build/releases/Broomm-macOS-home-anchor-left.zip) uses
the normal Broomm Application Support folder. The default `devbox run app-build`
remains a debug build. See the [application updater](docs/application-updates.md)
and [live platform matrix](docs/platform-support-matrix.md).

For the Intel PS3 option, open Emulator Settings → PlayStation 3 → RPCS3 Intel → Set up, confirm the reviewed download, then choose Set as default. Setup downloads the pinned official archive; Rosetta must already be installed. Both RPCS3 builds keep this profile’s existing PS3 saves, firmware and add-ons, with separate compilation caches. See [the Intel walkthrough and checks](docs/rpcs3-intel.md). The [Flutter capture-library comparison](docs/flutter-window-capture.md) is historical research; window capture has been canceled in favor of native loading counters.

Close interactive games first. Prerequisites are the existing tested `prototype-data/` bundles/core/resources and provided `roms/`, prepared through the earlier controller milestone; these tests do not download emulator binaries or install OS packages.

```sh
devbox run app-check
devbox run -- flutter test tool/smoke_managed_test.dart
devbox run -- flutter test tool/smoke_home_test.dart
devbox run -- flutter test tool/render_managed_test.dart
devbox run app-build
```

Run Flutter tests and the macOS build serially. Native tests use isolated copied binaries/profile data in `.tool-cache/research/managed-play/`, real ROMs and explicit synthetic controllers; expect six pairing/play/remap/normal-close results, and Home Play returning to Home. Repeated runs retain fixture progress/caches. PNGs are in its `previews/` folder. After every fixture process has exited, that research directory can be removed to reclaim test copies without deleting normal app/prototype data. The normal app never enables these synthetic sources. See [scoped evidence, provenance and remaining work](docs/managed-emulators-and-play.md).

## Verify keyboard/controller navigation and motion

Use `devbox run app-run` with the existing development prerequisites above. A known RomM account with a multi-page catalogue is needed for Store checks; supported local emulator fixtures are needed only for game/pairing checks.

1. On Home, move along the tile row, then Down to **Open/Play** and Up again. The selected tile returns. At a row edge, another left/right press stays there. Up reaches the header; Down returns to the content selection.
2. In the Store, move through the recent rail and several grid rows, including a held direction. The row/column is retained and the focused card stays visible. Return Up to the search field: the view reaches its top and **Game Store** and **Search games** are visible. **Load more games** selects the first newly loaded game; the final row reveals **You're all caught up** when there is no next page. Reverse direction during a scroll: the previous animation must not carry the new selection away. Open details and go Back: the invoking card remains selected.
3. In details, move Up from **Download game/Play** to the outlined description. Up/down scrolls long text; Down at its end reaches the actions. In the platform picker, the current platform is initially selected and revealed. B/Esc cancels without changing the filter.
4. Open a controller keyboard from a password field. Navigate to its visibility button and activate it, then cancel and resume inline editing with Enter. Native controller Back ends inline editing before leaving the form. Keyboard arrows keep moving the caret while editing.
5. In Emulator Settings at desktop width, Right from **Refresh status** reaches **Import setup JSON**; Down reaches the next card's action. Right from **Verify setup** reaches **Remove**, while Down goes to the row below. Move down through several cards, then back up: the entire selected card, including its name, status and bottom padding, stays visible. Tab still visits actions in order. At narrow widths, buttons that wrap onto separate rows use Up/Down. At the first/last row, scrolling includes the view's heading/footer where these fit with the selection. An expanded card taller than the viewport keeps its active action visible. Down at the bottom stays there. Do not start setup/removal unless you intend those existing installation effects. In pairing, keyboard Enter activates the selected button; physical controller buttons/D-pad remain live test inputs with the existing join/hold chords.
6. Enable **Reduce motion** and repeat navigation. Focus scrolling, descriptions, setup expansion, background color, dialogs and screen transitions become immediate. The operating system's disabled-animation accessibility setting also takes precedence.

Verification commands (run serially):

```sh
devbox run app-check
BROOMM_RENDER_ROOT="$PWD/.tool-cache/research/navigation-followup/previews" devbox run -- flutter test tool/render_navigation_test.dart tool/render_shell_test.dart tool/render_managed_test.dart --concurrency=1
devbox run app-build
devbox run prototype-check-macos
```

The build is `build/macos/Build/Products/Debug/broomm.app`. Current widget PNGs and check logs are under `.tool-cache/research/navigation-followup/`; the earlier navigation record remains under `.tool-cache/research/navigation/`. Fixture data is isolated from normal accounts. These artifacts can be removed after checks finish. Native Home smoke retains its existing `.tool-cache/research/managed-play/home-data/` fixture progress; remove it only after all fixture writers exit. Ordinary navigation changes no game/save files; activation retains each action's existing effects. Physical input feel, Steam/gamescope and other native hosts still need owner verification. See [the evidence record](docs/navigation-and-motion.md).

To check the focus outline, turn **Reduce motion** off, open the controller
keyboard from a text field, and move between keys using the D-pad. The outline should shrink while moving,
travel as a small hollow circle on longer jumps, then expand into the new
control. Nearby moves may arrive before it finishes shrinking and should begin
expanding immediately. On Home, move from Game Store to the settings controls,
then change direction during expansion: the current ring shrinks again and
redirects without jumping or briefly growing over the old target.
Move sideways and up/down between Store portrait cards to compare pacing.
Move repeatedly along Home's rail while tiles grow and shrink, then reverse.
The ring should track both controls during scrolling. Repeat while Store
navigation reveals a row above the viewport. After arrival, the expansion
should stay centered on the selected control as scrolling finishes.

Leave a control focused for a few seconds. The mint-to-teal colors should
rotate slowly around the outline even while its shape stays still. Repeat in
a compact window and at 50% and 150% UI scale. Scroll or resize the selected
control, then open and close a dialog. Enable **Reduce motion** in Appearance:
focus changes become immediate and the color cycle freezes. The platform's
disabled-animation preference has the same effect. Hiding the app pauses the
color animation; returning resumes it without a trail from old controls.

For Home artwork, turn **Reduce motion** off and select a game whose hero is
wider than the visible background. It should begin against the left edge,
pause for three seconds, pan right over 20 seconds, pause for three seconds,
then return over 20 seconds. The logo, tile and actions stay still. Select
another game to restart its artwork from the left. Fitting artwork stays still;
Reduce motion holds the left crop. Hiding the app pauses the pan.

For reproducible offscreen Home/Store scrolling, keyboard, tile-to-settings
and resting-gradient keyframes using isolated fixture data, run:

```sh
devbox run -- flutter --suppress-analytics test --no-pub tool/render_focus_motion_test.dart
```

The PNGs are in `.tool-cache/research/focus-circle/previews/` (override
with `BROOMM_FOCUS_RENDER_ROOT`). This fixture changes no emulator, account or
save files; its output directory can be removed after the command finishes.

## Verify 3DS updates and DLC

Use the macOS Apple Silicon build above, a signed-in RomM 5.4 account and the configured tested Azahar installation. Put decrypted, unpacked CIA packages in a game's `updates/` (or `update/`) and `dlc/` subfolders and rescan that game in RomM. The game detail API must list those files; merely copying files to the server before a scan is insufficient. Each package must match the base game's title and region.

1. For the already installed **Super Smash Bros. for Nintendo 3DS**, select its Home tile and press **Select/Back**, click **Options**, right-click or long-press. Choose **Download Updates and DLC** with D-pad/arrows and A/Enter or click. Broomm checks RomM, reuses the already downloaded verified DLC when possible, imports it through Azahar and applies it to your profile. It does not download the base game again.
2. Wait for the completion card, then **Play** and check the game's DLC. Repeating the menu action should report **Updates and DLC are up to date** without another transfer/native import. Missing or changed Broomm-owned deployed content is repaired from the verified cache. Extra untracked files cause a visible preservation error.
3. For a fresh 3DS game, choose **Download game** in the Store. Its normal download is followed automatically by update/DLC verification and native installation. Home shows **Installing…** until that game is ready. Optional artwork selection follows installation. If Azahar is not configured, or a CIA is unsupported/corrupt, the completed base game remains on Home with an error; configure Azahar/fix the source and use **Download Updates and DLC** to retry.
4. When another authorized profile plays, its private emulator data receives the shared add-ons while its progress remains separate. For a disposable test installation, choose **Delete** and confirm: ROM/artwork/packages and its owned native content are removed across profiles; saves/states are retained. Add-ons still used by another installed version stay installed. Redownload to check progress retention. Nothing is deleted from RomM.

Transfers/imports show phases and a cancellation action. Close gameplay before changing/removing add-ons. Interrupted publication or cleanup retains a checkpoint; retry the menu action or Delete to finish. Do not delete lock files, private emulator roots or progress as a recovery shortcut. Shared sources/manifests live under `<data>/addons/<server>/<rom>/`; native content is copied into `<data>/profiles/<profile>/emulators/azahar/`. Existing private configuration and all progress stay there. This milestone supports macOS ARM64 Azahar; other emulator/host import adapters remain pending.

Automated checks, run serially:

```sh
devbox run -- flutter --suppress-analytics analyze
devbox run -- flutter --suppress-analytics test
devbox run -- flutter --suppress-analytics test tool/check_3ds_addons_test.dart --reporter expanded
```

The last command needs the supplied Smash Bros. CCI/DLC already downloaded in `broomm-data` and its configured managed Azahar; `BROOMM_ADDON_SOURCE` can select another prepared data root. It uses isolated APFS copies, performs real native import/repeat/profile deployment/removal, preserves test progress sentinels and writes `.tool-cache/research/3ds-addons/native-workflow.json`. It does not change the normal installed game or profiles. Once its processes exit, `native-workflow-*` fixture directories in that research folder can be removed to reclaim space. Live authenticated transfers, actual update-CIA gameplay, in-game DLC visibility and other native hosts remain owner/platform checks. See [implementation, source contracts and evidence](docs/3ds-updates-and-dlc.md).

## Verify downloads, DS and PS3 resources

Use the current Apple Silicon build with this checkout's `prototype-data` pack and a RomM 5.4.0 account. In Emulator Settings, expand Nintendo DS, review melonDS and confirm Setup. Its official 1.1 source is `prototype-data/melonds/melonDS.app`; the pinned inventory is in setup assets. System emulator configuration is untouched. Linux/Windows/Android native verification of these additions remains pending.

1. Queue two Store games. Choose mapped SteamGridDB icon/background/logo immediately, then open Downloads in the top Home row. Observe up to the configured number of transfers followed by the waiting queue, without a progress overlay. Cancel, then Retry or Remove downloaded data. Removal clears partial files and that transfer's artwork, retaining saved progress and any base game verified before an add-on failure.
2. Traverse a long Home rail with left/right: selection stays nearer the middle, bounded by either end. Store Search matches adjacent button heights. Pointer selection edits the original input; keyboard Enter enables typing and Escape restores navigation. Controller X/search or A on a field opens the docked keyboard in the same window. A selects keys, X deletes backward, Shift/Caps changes case/symbols, Enter/Done submits and B dismisses without submission. Password visibility stays beside the original field.
3. Download a DS `.nds` game and Play from Home. Wait for loading, join with L1+R1, test mappings and hold Start to play. The established R3+Select menu pauses/remaps. Save in-game and close normally. **Use existing save file** accepts an ordinary raw `.sav` or ZIP containing one, copies it into private melonDS storage and appends a native `.sav` version to this profile/game's `BROOMM` slot. DSV containers require external conversion. States retain their verified build/host group.
4. Put one PS3 PUP in that platform's RomM BIOS/firmware catalogue and rescan. Grants/client tokens need `firmware.read`; old remembered grants may need one new sign-in. Play a PS3 game without configured firmware: expect checking/downloading/verifying/installing before pairing. A second launch reuses firmware. Existing configured firmware is retained. Missing/ambiguous PUPs or bad checksums produce errors without selecting arbitrary resources.
5. Put unpacked title/region-matching `.pkg` files in the PS3 game's `updates/` and `dlc/`, with any required exact-content-ID `.rap` files in its manifest; rescan. A new download imports them automatically. Select/Options → **Download Updates and DLC** checks an existing game's differences/repair without downloading the base. Repeated checks report up to date. Delete removes owned native content across profiles while retaining savedata, unrelated files and content claimed by another installed ROM version. Real PKG/gameplay acceptance still needs owner testing.
6. For an encrypted PS3 disc, keep `Game.iso` and `Game.dkey` together in RomM and include both in its scanned file manifest. Download the game: Broomm retains both beside each other, inspects the ISO's title metadata without extraction and passes the ISO path to RPCS3. RPCS3 reads the adjacent key natively; no key text enters command arguments or logs. Already installed ISO/key pairs can be launched directly. A first boot can spend several minutes compiling before controller pairing appears. Decrypted ISOs and extracted `PS3_GAME/USRDIR/EBOOT.BIN` remain supported.

Data effects: game files remain in `library/`; new artwork is in `home-artwork/<server>/<rom>/`; queues are in `downloads/<server>/<profile>/`. Legacy artwork remains readable. Firmware is a shared managed resource plus a private profile copy; PS3 generations live in `addons-ps3/`. Progress remains in `cloud-saves/` and private emulator trees. Installer logs are bounded in `diagnostics/`. Delete through the UI; keep locks/checkpoints in place.

Run serially with interactive games closed:

```sh
devbox run -- flutter analyze
devbox run -- flutter test
devbox run -- flutter test tool/check_installer_guard_test.dart tool/check_ps3_firmware_test.dart --concurrency=1
devbox run -- flutter test tool/check_melonds_test.dart tool/check_switch_progress_test.dart --concurrency=1
devbox run -- flutter test tool/render_library_followup_test.dart
```

Native checks require the existing supplied firmware/ROMs and pinned pack. Isolated copies and rendered PNGs are under `.tool-cache/research/library-followup/`. Remove fixture directories only after their native children exit; retain normal profile storage. See [the follow-up](docs/library-and-progress-followup.md) for exact evidence and limits.

## Verify managed cloud saves

Use RomM **5.4.0**, the configured macOS native pack and an account/token with `assets.read` and `assets.write`. Old remembered read-only grants need one new sign-in, available after a permission failure in the save dialog. No password is retained. Close other Broomm game/setup operations before testing.

1. Launch an installed SNES, 3DS, DS, GameCube, Wii, PS3 or Switch game from Home. Broomm checks only this account/game's latest `BROOMM` slot version in the **Broomm** emulator namespace before pairing. Existing local and remote progress require a choice when there is no common baseline. First play without progress creates no empty remote save. The first Switch launch initializes/binds native save storage, closes its writer, then restores cloud progress before the gameplay launch. With no BROOMM history, a legacy unslotted `broomm` bundle can migrate once; its source stays unchanged.
2. Save inside the game, then close the emulator normally. Broomm returns with a sync screen. Wait for completion or choose **Keep local save and finish later**. RomM should show a new `Broomm [yyyy-mm-dd_hh-mm-ss]` version in slot `BROOMM`, retaining earlier versions. DS uses raw `.sav`, SNES raw `.srm`, and native directory/multifile saves use `.zip`. The smaller old DS `broomm` file was a compressed bundle; its replacement exposes the original native bytes. Save states stay on the device. Routine sync leaves prior versions, state assets and unrelated slots unchanged.
3. From that game's Select/Options menu, choose **Use existing save file**. The picker focuses the newest available save when the list loads. Select a source (20 entries per page) and confirm. The selected source remains unchanged; local progress adopts its contents and Broomm appends a new BROOMM version. Supported sources are Broomm backups or the documented native exports; for Azahar, ZIP the complete `data` directory including `00000001.metadata` and `00000001/`. Raw console `.sav` conversions are not guessed.
4. Choose **Backup savefile**, enter a name such as `Before the final boss`, then **Create backup in RomM**. It creates a separate ordinary-save backup with the appropriate extension. An existing filename is refused. An interrupted retry resumes its original recovery snapshot; the dialog explains this. Later automatic sync still uses only BROOMM history.
5. **Cloud saves → Sync / resolve conflict** retries explicitly or offers device/cloud progress when both changed. Both copies are retained locally until a choice succeeds. On a second device with the same account, the same-ROM/native-format save should pull before play; this gameplay check still needs owner verification. Old mixed save bundles can supply their ordinary save while preserving local
   states. If the newest historical version contains only states, use **Use
   existing save file** to explicitly select an earlier ordinary save.
6. Play offline, save and close normally. Keep the local-pending notice. When the same account/server is active again, idle retry runs one pending game every 45 seconds. If the managed remote is unchanged from its baseline, pending progress uploads; otherwise choose a version through Cloud saves. Changing profile/server cancels and drains the prior operation. Deleting the game preserves progress and pending snapshots; retry does not need the ROM installed.

Ryubing synchronizes only the verified current program/account's committed save directory and matching device save, excluding account/index/system metadata. RPCS3 has a title-prefixed savedata adapter but no real gameplay-progress fixture; PS3/Switch states are unsupported here. Raw Dolphin memory cards, unsupported imports and other native hosts remain gated or unverified in [the current version-history record](docs/slotted-saves-and-ps3-iso.md). Appending versions preserves concurrent uploads. Divergent ordinary saves still require review.

Run checks serially:

```sh
devbox run -- flutter analyze
devbox run -- flutter test --concurrency=1
devbox run -- flutter test tool/check_cloud_progress_test.dart --concurrency=1
devbox run -- flutter test tool/check_cloud_session_test.dart --concurrency=1
devbox run -- flutter test tool/check_ps3_iso_test.dart --concurrency=1
devbox run -- bash tool/build_app.sh --release
```

Native checks use isolated APFS copies and the supplied ROMs. They do not upload normal progress to the owner's server or print credentials. The file check restores copied saves and round-trips native exports, including Pokémon Ranger's `.sav`. The session check starts/closes real RetroArch and checks writer shutdown, lock ownership and fixture-server readback. The PS3 check needs the existing downloaded 3D Dot Game Heroes ISO/`.dkey` and configured RPCS3; it boots in isolated storage, pauses/resumes and closes normally. Logs/evidence are in `.tool-cache/research/cloud-saves/` and `.tool-cache/research/slotted-saves/`. After fixture children exit, their `native-progress-*`, `native-session-*`, `native-ps3-iso-*` and `live-native-*` directories can be removed. Keep normal `broomm-data/profiles/` and `broomm-data/cloud-saves/`; never delete stable locks while Broomm or an emulator might be alive. The separately recorded live DS check appended valid BROOMM versions using isolated local progress; all earlier remote saves were retained. No remote saves are automatically deleted by Broomm.

## Verify controller keyboard shortcuts and RPCS3 cache reuse

1. Open a text field using controller A. The keyboard stays docked under the original field. Use **Y** for Space, **X** for Backspace, **hold L2** for Shift across several characters, **L3** for Caps Lock, **L1/R1** for caret movement, **R2** to submit (Start also works) and **B** to dismiss. The matching badges appear on the keys. All rows use the same column grid, and both Shift keys are two columns wide. Try 2 → W → S → Z → Space with Down, then return with Up: the column should remain consistent through Space. Resize the window and repeat with Shift held. Caps Lock and held Shift invert letter case together. Ordinary key selection with A remains available.
2. Check an existing selection and an emoji: replacement/deletion and caret movement preserve Unicode boundaries. Switch away from Broomm while holding L2, release it and return; Shift should be clear. A dialog above the dock must not let shortcuts edit its covered field. Close/reopen the keyboard and confirm ordinary typing still works. Pointer input remains inline without the dock.
3. For the PS3 check, use the existing managed RPCS3 and downloaded encrypted 3D Dot Game Heroes ISO/key. With interactive games closed, run the native cache check below. It copies configuration, firmware and caches into isolated storage, launches twice and reports cached PPU objects reused/changed plus time to pairing readiness. The measured macOS runs each took about 187 seconds while preserving all 204 PPU objects and 155 shader files. The remaining work sampled inside Vulkan/MoltenVK shader conversion; the current pinned pipeline compiler does not persist its driver cache. This build leaves graphics/cache settings unchanged. See [the investigation](docs/loading-preview-and-keyboard.md).

```sh
devbox run -- flutter test test/console_keyboard_shortcuts_test.dart test/console_field_navigation_test.dart --concurrency=1
devbox run -- bash tool/test_macos.sh -only-testing:RunnerTests/RunnerTests/testGameControllerKeyboardShortcutEvents -only-testing:RunnerTests/RunnerTests/testHeldShiftWaitsForEveryControllerRelease
devbox run -- flutter test tool/check_rpcs3_cache_test.dart --concurrency=1 --reporter=expanded
```

The native keyboard tests use synthetic GameController snapshots; verify physical buttons on your controller separately. Other native hosts remain pending. Cache checks change only disposable profile/emulator copies and their local logs, without remote RomM writes. After their children stop, `native-cache-*` under `.tool-cache/research/loading-keyboard/` can be removed. Do not remove normal profile caches or alter unreadable RPCS3 log permissions.

The owner canceled window capture. RPCS3 now uses native loading counters instead; see the current walkthrough below. Earlier capture-library documents remain historical research, with no capture dependency or permission added.


## Verify download limits, cloud badges and emulator configuration

Use the current macOS build, your RomM 5.4.0 account and the configured tested emulator pack. Existing sign-ins, games and private progress are retained. Quit interactive emulator sessions before native checks.

1. Open **Broomm settings → Downloads**. **Maximum simultaneous downloads** cycles from 1 to 6 (default 3). Queue several different games in Store, select their artwork and open Downloads. Each active game has its own progress and Cancel action. Changing the limit starts waiting work when capacity allows; lowering it lets active transfers finish. Add-on installation waits its turn and waits for gameplay to stop.
2. Leave **Verify game checksums** off for normal downloads: HTTP/manifest sizes and completed file lengths are still checked, with no second full-file CRC scan. Turn it on to request that scan. Firmware, executable, add-on and save verification retain their separate checks.
3. Inspect the top-right corner of Home game icons. Green cloud/check means the last sync was confirmed; amber cloud/sync means waiting to sync; red cloud/off means attention is needed. After downloading a supported game with a configured emulator, leave Broomm idle: its first sync runs automatically. A game without local or managed remote progress becomes green without an empty upload. Existing BROOMM progress is restored safely; unrelated slots are left alone. Signing in also initializes legacy installations. Missing emulator setup or Switch's first native save-identity initialization can defer this until ready. Play/quit still synchronizes progress, and **Options → Cloud saves** handles conflicts. Badges do not continuously poll all remote saves.
4. In **Emulator Settings**, the effective default has a green outline. **Open emulator** opens the native application without a ROM using this profile's private settings. Broomm stays visible and navigable; it does not watch the emulator, wait for it to close or prevent Broomm from quitting. Close the emulator through its own UI when finished. Native file locks protect its data from competing writes until then. Azahar opens through macOS's `.app` bundle mechanism, avoiding its direct-executable warning. Input routing required by gameplay remains managed; unrelated graphics preferences are retained. See [launch behavior and verification](docs/emulator-opening.md).
5. Open a PS3 game through either RPCS3 choice. During startup, expect native file/module counts and a phase progress bar. Between phases it becomes indeterminate; the counter may reset. Pairing still waits for native input/pause readiness. No window capture or graphics/cache setting change is involved.
6. For Gran Turismo 6, use **Options → Download Updates and DLC**, or Retry its failed download in Downloads. The installed base game is reused. Package files now coexist with game-created title data; replaced metadata is retained for restoration on uninstall. A copied-data integration check installs/reuses/removes the cached native DLC and restores all 579 original files exactly. Actual in-game DLC visibility remains an owner gameplay check.
7. On the virtual keyboard, hold **L2** for Shift and press **R2** for Enter. Y/Space, X/Backspace, L3/Caps, L1/R1/caret and B/dismiss remain available. The gameplay gyro chord L3+R2 is unchanged.
8. If another Broomm copy owns Downloads, the saved queue stays visible with a read-only notice. Quit that copy normally, then select **Refresh downloads**; interrupted jobs offer Retry/Remove. Never delete `queue.lock` to bypass its owner. An already running older app should be closed before using the new PS3 file-ownership format.
9. With the installer-fix build, installing a newly available PS3 package through either RPCS3 choice should complete without macOS's “RPCS3 quit unexpectedly” alert. An unchanged add-on check reuses installed content and does not exercise the native installer. Genuine package failures remain visible in Broomm; the [scoped fix/checks](docs/rpcs3-installer-exit.md) describe the strict success criteria. See the [platform matrix](docs/platform-support-matrix.md) for all 29 server platforms, candidate choices and remaining integration gaps.

```sh
devbox run -- flutter analyze
devbox run -- flutter test
devbox run -- flutter test tool/check_emulator_configuration_test.dart tool/check_installer_guard_test.dart --reporter expanded
devbox run -- flutter test tool/check_rpcs3_loading_test.dart --reporter expanded
devbox run -- flutter test tool/measure_download_verification_test.dart --reporter expanded
devbox run -- flutter test tool/check_gt6_addon_recovery_test.dart --reporter expanded
devbox run -- bash tool/build_app.sh --release
```

The native startup checks use disposable profiles in `.tool-cache/research/downloads-status/`, read the supplied PS3 ISOs/keys and do not upload progress. No-game startup tests terminate only their disposable processes for cleanup; native user-driven preference changes/normal quit remain owner acceptance. The loading test waits through real cold compilation (about twelve minutes for both builds here), then closes through the ordinary session supervisor. Exact results, failed experiments and host scope are in [the evidence](docs/downloads-and-status.md). After every fixture child exits, `native-loading-*`, `native-configuration-*` and remaining `verification-*` folders there may be removed. Preserve normal `broomm-data/profiles/`, cloud recovery and stable lock files. The release ZIP remains a checkout-bound development build; Linux/Windows/Android native verification and notarized distribution are not established by these macOS checks.

The GT6 file check requires the existing BCUS98296 installation and cached native package output. It copies them into `.tool-cache/research/cloud-queue-gt6/gt6-files-*`, exercises production file ownership, then verifies the original profile/registry are unchanged. It does not launch RPCS3, redownload packages or upload saves. Those isolated `gt6-files-*` folders can be removed after the check; keep normal profile data, cloud snapshots and `.ps3-addon-originals` recovery files.

## RetroArch, Wii and Switch follow-up

The [colored platform matrix](docs/platform-support-matrix.md) now records 25 launch/save adapters, with 18 additional RetroArch platforms and separate native acceptance markers. PS4 remains normally browsable/downloadable, with no built-in emulator. Generic custom-emulator JSON import is not implemented yet.

1. In Emulator Settings, select a server platform → its RetroArch core → **Set up / Verify setup**, review the local sources and confirm. This installs the shared frontend plus pinned core pack. Development core inputs are prepared explicitly with `devbox run -- dart tool/prepare_retroarch_cores.dart`; no core is automatically updated. Required BIOS files must be in that platform's RomM firmware catalogue or an explicitly imported local `bios` resource.
2. Download a game, or select an installed Wii/Switch game → **Options → Download Updates and DLC**. Keep Wii packages as WADs and Switch updates/DLC as NSPs under `updates/`, `update/` or `dlc/`. Wii game-channel WAD bases are supported; system/IOS WADs are excluded. Expect native validation/import before completion, with repeat checks avoiding unchanged transfers.
3. For automatic Switch resources, configure **exactly one firmware ZIP, `prod.keys` and `title.keys`** in the Switch platform's **RomM BIOS/firmware catalogue**, then rescan RomM. Start the game or check its packages. Broomm installs missing private resources before pairing and retains existing configured resources. These are the exact filenames; there is no typo alias or automatic firmware update.
4. Play from Home, pair with L1+R1, then hold Start. R3+Select opens the paused pairing menu; L3+R1 swaps face orientation. New RetroArch routes use per-game/private save storage and the existing BROOMM cloud history. Single SRAM files use `.srm`; RTC/VMU/NVRAM companions remain together in a ZIP. State groups require the same frontend/core build. Some older games only create states, with no battery save.
5. Delete removes owned installed packages and shared ROM/artwork while preserving all progress. Content still used by another installed release is retained; after its last reference is removed the package cache is collected. Interrupted cleanup is retryable.

Native game tests now cover 17 of the 18 additional RetroArch routes; Jaguar CD is deferred at the owner's request. Fourteen have ordinary native-data round trips, with a separate seeded 32X EEPROM check. In-game DLC visibility, full special-peripheral/keypad mappings, physical controllers, cross-device saves and Linux/Steam/Windows/Android delivery need their separate acceptance. The [expansion record](docs/retroarch-wii-switch.md), [save follow-up](docs/retroarch-save-followup.md) and [Saturn verification](docs/saturn-verification.md) distinguish their dated results. No owner progress or remote saves are changed by those isolated checks.

## Verify RetroArch save corrections

The later [save follow-up](docs/retroarch-save-followup.md) supersedes the earlier five-route pending count and generic save labels. The [support matrix](docs/platform-support-matrix.md) distinguishes native saves, state-only cores, owner reports and remaining BIOS/media prerequisites.

1. Quit the earlier Broomm build and open the updated macOS build with the existing data directory and profile. No emulator update or reinstallation is needed.
2. On Crash n Burn/3DO, open **Options → Cloud saves → Sync / resolve conflict**. The retained raw BROOMM version should verify without the ZIP/conversion error. Normal play/quit should append a `.srm` version; older versions remain untouched.
3. On Crazy Taxi, sync from that menu or launch and quit normally. The single-game legacy shared VMUs are copied into private storage; the core uses its native disc-ID filenames. A nonempty VMU ZIP and matching states should synchronize after normal close. Keep the original `system/dc` cards until gameplay confirms the migrated progress. An ambiguous multi-game legacy history or conflicting private card stops migration and preserves both copies.
4. Play a compressed save-capable cartridge, such as Sonic 3, Shining Force: The Sword of Hajya or Phantasy Star, then quit normally. Existing native saves named after the outer ZIP are discovered and uploaded as `.srm`.
5. NES 1943 does not produce an ordinary save; no empty upload is expected. Atari 2600 and the pinned Lynx core retain cloud state support, without claiming ordinary cartridge EEPROM. Saturn's BIOS and native progress route are now verified; Jaguar CD validation is deferred.

Run `devbox run -- flutter test tool/check_retroarch_saves_test.dart --reporter expanded` with the documented local cached fixtures to repeat native capture/readback/restore checks. The test copies owner inputs under a writer lease, uses a fixture server and changes no owner progress or remote save. After all test children exit, its `.tool-cache/research/ra-save-followup/native-*` roots may be removed; retain normal profiles, cloud recovery and stable locks.

## Verify Saturn

Add **`mpr-17933.bin`** (USA/Europe) and **`sega_101.bin`** (Japan) to Saturn's BIOS/firmware in RomM and rescan. Both are 524,288 bytes. Configure Saturn's RetroArch card, download a game and select **Play**: Broomm should install missing BIOS files into the private profile before pairing. Join with **L1 + R1**, hold **Start**, then quit the emulator normally. Backup RAM (`.srm`), backup cartridge (`.bcr`) and console settings (`.smpc`) synchronize together in a native ZIP in **BROOMM**; state groups require the same frontend/core build.

The Legend of Oasis has passed native boot, pairing, pause/live remap, backup-memory round trip, state creation/loading and matched snapshot restore on macOS ARM64. These automated checks used disposable profiles and a fixture cloud endpoint, preserving all real progress. Repeat with `BROOMM_SAVE_PLATFORMS=saturn devbox run -- flutter test tool/check_retroarch_saves_test.dart --reporter expanded` after provisioning the local cached fixture. See [exact prerequisites, evidence and cleanup](docs/saturn-verification.md). No emulator reinstall or new Broomm build is needed for this BIOS verification.


### Setup/download performance preview (2026-11-02)

See [setup throughput](docs/setup-throughput.md) for measurements and the current
uncommitted Linux/macOS previews. On Linux, close the old app normally before
opening the new extracted `bundle/broomm`. Keep the whole bundle together; both
previews use the existing production data folder. In Emulator Settings, select
one RetroArch platform and confirm Setup: only that core should become ready.
Setting up a second platform reuses the frontend. Existing extra cores are kept;
Reset all emulators is an explicit option that preserves saves/states.

Linux Eden now uses its configured private keys/firmware/content root; it no
longer accidentally selects the generic portable `user` folder. Old files are
retained. The Wayland recommendation dialog is suppressed without changing the
selected backend.

For Eden, select Smash on Home → Options → Download Updates and DLC. The initial
large update installs with byte progress; smaller DLC packages follow. Launch
again after completion. Previously installed content may need one initial
verification to populate its local receipts. Later unchanged content uses file
metadata rather than rereading entire packages. If the old app is still handling
an install, cancel and wait for it to finish, or close it normally before changing
builds. Keep all game/progress/recovery data and lock files. Test previews disable
application updates until replaced by a normal CI release. No commit/push is made
until the Linux preview has been tested.


Current preview downloads: [Linux x64](build/releases/Broomm-Linux-x64-setup-speed-eden-preview.tar.gz)
and [macOS](build/releases/Broomm-macOS-setup-speed-eden-preview.zip). On the SSH
Linux machine, the extracted executable is
`~/Downloads/Broomm-Linux-setup-speed-eden-preview/bundle/broomm`.

### Linux ARM64 standalone setup

Open **Emulator Settings**, expand the desired platform and choose **Setup**
for Dolphin (GameCube/Wii), Eden (Switch), DuckStation (PlayStation), ARMSX2
(PlayStation 2), RPCS3 (PlayStation 3) or PPSSPP (PSP). Review the source on the
card and confirm installation. No external setup pack or distro detection is
required. The existing Armada DS/3DS cards stay separate. ARMSX2 selects its
4K/16K Linux build automatically; its card identifies the pinned nightly.

Configure required BIOS/firmware/keys through the existing platform setup and
launch a downloaded game from Home. Controller pairing and R3 + Select use the
same desktop flow. Ordinary progress uses the existing private per-profile cloud
contract; executable-specific save states remain separate. **Open emulator**
opens the private configuration independently. **Remove** retains progress.
Native ARM64 packages and acceptance limits are in the
[Thor support record](docs/linux-arm64-standalone-audit.md).

Current local ARM64 preview on the Thor:
`~/Downloads/Broomm-Linux-arm64-standalone-preview/broomm`. Close the existing
Broomm instance first. It uses the normal saved servers/profiles and library.
[Linux ARM64 archive](build/releases/Broomm-Linux-arm64-standalone-preview.tar.gz) ·
[current macOS preview](build/releases/Broomm-macOS-linux-arm64-support-preview.zip).
The PS3 title/host startup test remains unresolved and the Switch game check
requires configured keys; neither is counted as native gameplay acceptance.

### Thor launcher performance preview

Linux controller discovery now runs outside the UI isolate and filters out
non-gamepad devices before opening evdev descriptors. This removes the measured
two-second scan hitches without changing VRR or display/power settings.
Close the existing Broomm instance, then run the corrected Thor preview:
`~/Downloads/Broomm-Linux-arm64-input-latency-preview/broomm`. It uses the normal
server/profile/library data and download queue. Check controller navigation in
Home and Store, including during downloads and after reconnecting a controller.
The [measurement record](docs/linux-input-performance.md) distinguishes event-loop
verification from owner-performed rendered-frame/input acceptance.

[Linux ARM64 preview](build/releases/Broomm-Linux-arm64-input-latency-preview.tar.gz) ·
[macOS preview](build/releases/Broomm-macOS-input-latency-preview.zip).
