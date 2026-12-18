# Implementation plan

## Native macOS Cemu and Metal shutdown — 2026-12-15

[Release 1.0.2](https://github.com/Broomm/broomm-cemu/releases/tag/broomm-1.0.2)
was [built and published](https://github.com/Broomm/broomm-cemu/actions/runs/49631844871)
from 5ccb920e. The fork removes the erroneous release of the view-owned
Metal layer. Both downloaded images passed digest, signature and architecture
checks and [nine isolated game shutdown trials](docs/cemu-and-desktop-remote.md#verification-boundary).
Intel execution used Rosetta on Apple Silicon. Native Intel hardware, audible
output and whether Metal corrects the owner's visual glitches remain unverified.

The two macOS plans select the native architecture. Existing 2.6 installs
remain selectable until manual setup. Only the reviewed fork defaults to
Metal, and only without a saved choice. Linux and Windows retain upstream 2.6.
Both managed download and installation paths passed in isolated roots.
A real 2.6 to 1.0.2 upgrade kept the MLC path, a marker file and saved Vulkan
selection. A fresh Apple Silicon installation launched Pokémon Rumble U with
the default Metal configuration and a Pro profile, reached the right title,
paused and exited via the overlay in 168 ms with the writer lock released.
The private no-game test and native cache/audio checks passed, including
ASan/UBSan for the native checks. Flutter analysis passed and the test suite
passed 925 tests with one skip. The universal macOS ZIP passed extraction,
signature checks and comparison of the packaged Cemu recipes and inventories.

## Wii U GamePad and Pro Controller selection — 2026-12-15

Desktop Cemu pairing runs before emulator launch and save preparation.
Broomm uses the existing local and remote source identities for both
pairing and gameplay. L1 + R1 or the illustrated selector changes type.
Cemu reads one DSU profile at startup. Rejoining a physical controller
keeps the type. The default for each launch is GamePad. Pro uses its
own native mapping IDs and skips the touch subscription.

Working tree based on b03d669, macOS 27.2.1, Apple M5 Pro, Cemu 2.6
under Rosetta, Vulkan and warm caches. The isolated Pokémon Rumble U
WUA fixture reached the expected title with a DSU reader in 5.859 s
(Pro) and 5.525 s (GamePad). Both runs closed via the overlay protocol,
released the writer lock and retained the expected native controller
type. See `build/pro/game.log`. These tests use neutral virtual input.
Analysis passed, 923 Flutter tests passed with one skip and all 17
RunnerTests passed. Tests cover shoulder and pointer selection, profile
replacement, input packets, assignment handoff and disconnection during
startup. Logs are under `build/pro/`. Physical Pro Controller gameplay,
remote visuals and native Linux and Windows checks remain outstanding.


## Cemu disconnected audio output on macOS — 2026-12-15

Cemu 2.6 failed TV audio initialization with an unavailable MOMENTUM 4
output and blocked during DSU shutdown. Broomm now checks selected Cubeb
outputs before launch and temporarily substitutes the default for absent
devices. The existing session journal recovers the original selection
after writer exit, including recovery on a subsequent launch.

Working tree based on b03d669, macOS 27.2.1 on Apple M5 Pro. The native
probe reported the saved headphones absent and the built-in speaker
available. An isolated Pokémon Rumble U WUA run under Rosetta with Vulkan,
warm caches and the Fosi Audio SK02 system default used the probe result
through the Dart test adapter. The title appeared in the receipt at
5.405 seconds. Overlay shutdown exited with status zero in 369 ms, released
the writer lock and restored the saved output. No selected-device error
recurred. See `build/rumble/game.log`. Analysis passed, 918 Flutter tests
passed with one skip and 17 native RunnerTests passed. Listening and
reconnecting the physical headphones in the packaged app remain owner
checks. Device changes during play are outside this launch check.

## Desktop focus loss and Resume — 2026-12-15

The owner reported successful Mac gameplay after the Metal and CoreAudio
changes, then reported losing controller assignments on switching apps.
macOS Cemu now sends neutral samples with the same connected controller
identity when the game and launcher are in the background. The desktop
model watches foreground ownership during active play, at most ten times
per second. It waits for the emulator to own focus after each handoff
before treating another known owner as a pause request. Unknown window
ownership does not imply a disconnect. The shared menu focuses Resume
first when pairing is valid. Actual disconnects still require pairing.

Working tree based on b03d669. On macOS 27.2.1, analysis passed, 915 Flutter
tests passed with one skip and all 16 RunnerTests passed. Tests cover
assignment retention, repeated handoff, missing and delayed observations,
real device removal, the native neutral report and menu activation by
controller and pointer. See `build/focus-all.log` and `build/focus-native.log`.
Physical app switching remains an owner check. Windows and Linux native
checks remain outstanding. Linux uses X11 foreground window ownership
when available. Native Wayland foreground tracking is unavailable.

## Appearance scale sliders — 2026-12-15

On main based on `d1a0fe7`, both [Appearance controls](README.md#home-and-save-sync-preview)
offer 25–400% in 25 percentage point steps. Pointer drags preview before
release. Arrows and controller directions step from the current preference,
including legacy 90% and 110% values. UI enlargement preserves a minimum
320 × 240 logical layout where possible. The saved preference continues
to apply when the window grows. Logo artwork still fits around Home actions.

Local macOS Flutter tests covered a simulated 3840 × 2160 viewport, both
sliders at 400%, resizing to a small window, logo and action geometry,
controller input and preference reload. Analysis and formatting passed.
The full suite recorded 875 passes, one skip and one existing failure
in the Intel RPCS3 prerequisite check because Rosetta is unavailable
(`build/scale-all.log`). The universal macOS ZIP and extracted signature
passed verification. Physical TV and other native hosts remain unverified.

## Cemu Metal cache and CoreAudio — 2026-12-15

On macOS 27.2.1 (26B8132), M5 Pro, Cemu 2.6 under Rosetta, the owner
confirmed Pokémon Rumble U gameplay but heard silence with either output
selection. Metal could not create its cache in the Darwin cache directory.
CoreAudio rejected 256-frame requests against a 140-frame limit.

The local macOS bridge on b03d669 redirects the cache query and increases
output render capacity. Isolated launches with copies of the same WUA and
shader cache measured 28.865 s from process preparation to title readiness
before the change, 9.066 s with an empty Metal cache and 5.591 s with the
generated cache reused. The last run used the explicit MOMENTUM 4 output
instead of system default. Both release bridge runs exited normally with
writer release and no matching Metal cache or frame-limit errors.
Temporary instrumentation measured nonzero audio buffers on both routes
at 44.1 kHz device rate. Listening confirmation remains with the owner.
Logs are in `build/av/{base,output,final}.log`. The archive and extracted
signature, analysis, 67 focused tests, native capacity/cache tests and
their sanitizer run passed. Run `bash tool/ci/run.sh bash tool/check_cemu_macos.sh`
with or without `--sanitize` to repeat the native checks.

## Cemu audio on macOS — 2026-12-15

The owner confirmed gameplay after the Vulkan change and reported silence.
An isolated Cemu 2.6 run under Rosetta reproduced the saved DirectSound
and empty TV device pair. The macOS adapter now handles that pair as well
as missing settings. The updated no-game fixture verified Cubeb and the
default TV device after closing Cemu. Analysis and 67 focused tests passed.
Audible game output remains an owner check.

## Cemu renderer on macOS — 2026-12-15

Cemu 2.6 crashed in OpenGL initialization under Rosetta with no graphics
API in the portable settings. The shared Cemu setup path now supplies
Vulkan for missing macOS selections, including existing profiles.
The focused Flutter checks passed (64 tests). The real no-game macOS
fixture verified that Cemu retained Vulkan after a normal exit in an
isolated profile. In-game rendering remains an owner check.

## Wii U desktop session corrections — 2026-12-15

Working tree on `9d50661` in PR #23. A single absent title sample previously
requested normal closure. Session control now neutralizes input and waits
for fresh observations of an idle application for two seconds. Startup
reports an actionable delay after 90 seconds and accepts late readiness.
Windows shows the launcher over a paused Cemu and relinquishes that priority
on resume or exit. The versioned layout journal now restores both windows’
geometry. Guest disconnect cancels touch without releasing a local controller.
See the [desktop checks](README.md#wii-u-desktop-checks).

Local Apple Silicon checks passed static analysis, formatting, the focused
desktop tests and all four original reproductions (one transient title and
three geometry keys). The full Flutter run recorded 901 passes, one skip and
the existing RPCS3 Intel prerequisite failure in `test/setup_delivery_test.dart`
because Rosetta is unavailable. Logs are in `build/wiiu-all-final.log`,
`build/wiiu-focused.log` and `build/wiiu-repros.log`. The Windows fixture
now checks paused menu visibility, temporary topmost state, minimization
recovery and normal launcher restoration. Native Windows and Linux execution
of these changes and real Wii U gameplay on all desktops remain unverified.

On `f582033` the [macOS Flutter check](https://github.com/Broomm/broomm/actions/runs/49555097078/job/152579409747)
read the changed-title warning before the host processed the simulated
receipt. A 40 ms delay between fixture sampling and receipt delivery
reproduced the empty warning list locally. Waiting for the host status
passed the same experiment and 102 focused tests with unchanged assertions
and deadlines. Linux and Windows checks passed on that revision, including
the Windows pause fixture. Physical window focus still needs a device check.

## Desktop fullscreen launch — 2026-12-14

Linux requests fullscreen before the first map in a detected Gamescope
session and sizes the initial window from the virtual monitor. The independent
Play path reads GDK, AppKit or Win32 window state before showing the loading
overlay. It passes a fresh fullscreen request to the game session each time.
The existing Remote screen layout takes precedence for two-window capture.
Settings-only launches and Android are unchanged.

RetroArch, melonDS, Azahar, Dolphin, DuckStation, PCSX2, ARMSX2, Ryubing,
Eden, PPSSPP and Cemu use per-launch arguments. Astris and RPCS3 use the
native bridge when gameplay starts after pairing. Later menu transitions
continue to follow the emulator's current mode. See the
[Linux implementation notes](docs/linux-standalone.md#fullscreen-launch--2026-12-14)
and [owner check](README.md#desktop-fullscreen-check).

On macOS 27.2.1 ARM64, working tree based on `57837a7`, Flutter analysis
and 44 focused tests passed. Six AppKit fixture cases passed, including
a windowed game entering fullscreen after pairing. The Gamescope environment
detector and RPCS3 Qt window fixture also passed locally with AddressSanitizer
and UndefinedBehaviorSanitizer. These checks use simulated session markers
and Qt objects. Actual Linux/Windows execution, Gaming Mode resolution, and
real emulator display and input checks were outstanding at this stage.

The full Flutter run had 889 passes, one platform skip and one unrelated
failure in `test/setup_delivery_test.dart`. The RPCS3 Intel prerequisite
check failed because this host cannot run `/usr/bin/arch -x86_64 /usr/bin/true`
without Rosetta. Local logs are in `build/fullscreen-complete.log`,
`build/fullscreen-focused-final.log`, `build/fullscreen-native-final.log`
and `build/fullscreen-analysis-complete.log`.

The initial fullscreen implementation was tested on [PR #23](https://github.com/Broomm/broomm/pull/23) before being separated for main. The [bootstrap record](docs/ci-devbox-bootstrap.md)
covers the Windows archive extractor, Maven rate limit and Mesen dependency
resolution fixes. At `3004513`, [all main workflow jobs](https://github.com/Broomm/broomm/actions/runs/49337039447)
passed while the separate Mesen build lacked its Dart package map.
At `c722b0d`, [all four Mesen ABIs](https://github.com/Broomm/broomm/actions/runs/49337659848)
and [all five app packages and desktop Flutter checks](https://github.com/Broomm/broomm/actions/runs/49337659823)
passed. GitHub cancelled the [native macOS job](https://github.com/Broomm/broomm/actions/runs/49337659823/job/151823817727)
before any step ran because no hosted runner acquired it. The overall run
failed. The local universal macOS archive passed ZIP integrity and strict
signature checks after extraction. Gamescope visual acceptance remains open.

At [`803a22e`](https://github.com/Broomm/broomm/actions/runs/49341862414),
native macOS checks passed and the macOS packaging job could not acquire a
runner. Those PR results cover the combined branch. The standalone main
change excludes the unmerged Wii U and desktop Remote screen work.

## Cemu and desktop Remote screen — 2026-11-27 (in development)

The owner approved full Cemu setup, launch, native saves and Remote screen,
plus best-effort Linux/Windows hosting on `codex/remote-wiiu-desktop-hosts`.
Approved `xml` 7.1.0 is pinned with resolved dependencies. The concrete walkthrough,
prerequisites, storage and verification boundaries are in
[the Cemu guide](docs/cemu-and-desktop-remote.md).

Implemented paths include reviewed Cemu 2.6 recipes for macOS Intel/Rosetta,
Linux x64 and Windows x64; private versioned portable launch copies with stable
MLC; exact native RPX/WUA base-title inspection; account 80000001/common ordinary
save boundaries; one native DSU GamePad with buttons/sticks/triggers/touch; kernel
pause and normal closure; and 16:9 remote geometry. No OS virtual input device is
created. Windows includes pre-entry writer admission and identity-bound pause.
Linux adds X11/XWayland secondary-window capture for existing melonDS/Azahar,
plus process-local input. Desktop servers remain available from application
startup. Android hosting, Linux native Wayland capture, Cemu Linux ARM64,
additional Windows emulator runtimes, Wii U add-on installers, gyro/rumble and
multiplayer remain outside this milestone.

Local macOS static analysis and all **885 Flutter tests** pass (one existing
Linux-only skip). Fifteen focused Cemu/capture tests include actual UDP protocol,
source identity replacement, held resume cancellation, native save exclusion,
settings reset preservation, interrupted layout restoration and exact captured
window identity. A real reviewed Cemu 2.6 no-game run under Rosetta verifies the
private portable anchor, kernel writer PID/birth lock, kernel pause/resume,
rejection of changed birth identity and normal exit. The extended check also
confirms Cemu consumes the private DSU controller profile over actual UDP, refuses
a second session while its native writer survives coordinator loss, and recovers
a frozen orphan through a normal application close. A real startup race was
corrected by waiting for native application-window readiness after writer admission. No ordinary application
profile or save was used. Logs are `/private/tmp/broomm-wiiu-final-flutter.log`,
`/private/tmp/broomm-wiiu-final-analyze.log`,
`/private/tmp/broomm-wiiu-storage-tests.log` and
`/private/tmp/broomm-wiiu-native-cemu.log` on the development host.

PR [#23](https://github.com/Broomm/broomm/pull/23) tracks exact-revision CI.
Run 46020880872 completed: desktop packages built, with shell-lint, Windows
reset/library linkage and Linux test include-path failures. Corrections at
0a3e212 pass all Linux/macOS checks, independent Linux sanitizers, native macOS,
and all desktop packages in completed run 46022218468. Windows Flutter tests
pass there, but its native fixture identifies a loader-initialization deadlock;
the helper now traps/restores the actual AMD64 PE entry instead. Android's
package fails on an external Maven Central HTTP 429 for pinned Kotlin metadata;
no dependency version or assertion is relaxed. Follow-up CI and current package
verification are tracked in the PR. Real Wii U gameplay/stream/save round-trip
remain pending.
The native Windows fixture exercises the shipped injector/writer before entry,
normal close after kernel pause, and rejection of changed birth/token/lock file.
Two additional controller regressions reproduce and correct the frozen-heartbeat
resume race: a long kernel pause keeps its old receipt until the worker runs,
and a real stopped heartbeat still blocks input even after an active-route
refresh. Only a confirmed resume transition starts a fresh bounded heartbeat
interval. The original long-pause case fails before this correction and both
boundaries pass afterward. Incomplete layout journals are rejected without clearing saved preferences,
including missing owned keys. The Linux recovery fixture adds a stopped Cemu writer; neither fixture substitutes
for physical gameplay. The owner has been asked for a suitable local Wii U game.


## Release CI recovery — 2026-11-26

Remote screen was squash-merged as `0ea874d`, but its production workflow
[45842681632](https://github.com/Broomm/broomm/actions/runs/45842681632)
failed. All five packages and the Linux/macOS gates passed. Five Windows UI
tests failed while removing fixture directories with error 32 (file in use),
so the publish job was skipped; the last published stable at investigation start
was `v0.1.30`.
Package success and the owner's tablet acceptance did not establish release
success.

The affected fixtures now own their real remote service, start it outside the
widget test's fake clock, supply it to `BroommApp`, and await its shutdown before
deleting storage, alongside download/cloud shutdown. Supplied services remain
caller-owned; ordinary app construction still creates and closes its own service.
This waits for the remote history's asynchronous startup and settings lock.
Two regressions cover unmount while another process holds the production
remote-settings lock, and shutdown after invalid saved settings. No deletion
retry, test skip or relaxed assertion is added. All **30 affected Flutter cases**
pass locally on macOS, alongside static analysis and repository-wide formatting.
Native Windows, the remaining hosted gates, and actual publication must be
verified separately; the original failed run is not evidence for those results.
`AGENTS.md` now requires monitoring every pushed revision's CI
through completion and verifying publication after release-branch merges.

## Remote detail and Android focus decoration — 2026-11-26

The owner confirms Android frame rate improved after build 1212, while image
detail remains insufficient. Live host/client reports identify **1440×1080
H.264**, **VideoToolbox → c2.qti.avc.decoder**, at about **58 fps**. This establishes
real Android hardware reception after the permission correction. The last
steady intervals have no additional cumulative drops and report zero loss;
the session's earlier cumulative drop count is not treated as zero.

The source now targets up to **2560×1920 / 60 fps**, retaining a 4:3 image with
even codec dimensions. On macOS 14+, ScreenCaptureKit's point-to-pixel scale
caps output to the real cropped source pixels instead of enlarging a smaller
window. Older ScreenCaptureKit hosts retain the fixed ceiling; native pixel
measurement on those hosts is unverified. The shared sender's bitrate ceiling
is **50 Mbps**, allowing the larger image without forcing that network rate.
The private native melonDS check receives **2456×1842 H.264** on VideoToolbox,
about **2.9×** the previous pixel count. Its first measured receive interval is
46.4 fps during startup and its subsequent interval reaches **56.8 fps**, with
zero reported loss/drop. The live owner check below establishes tablet acceptance.

The screenshot's thin full-window green border matches Android's native
default focus highlight, separate from Broomm's focused-control decoration.
Both application themes now disable that fallback highlight in both resource
variants. The read-only native probe uses `FrameLayout(context, attributes)`,
matching the pinned FlutterView's actual superclass initialization. All four
installed day/night × launch/normal combinations report **highlight disabled
and keyboard focus preserved**; the unmodified platform parent remains an
enabled-highlight positive control. The probe's initial one-argument `View`
constructor bypassed styled attributes; that diagnostic is retained separately
and is not treated as a valid theme check. No OS accessibility preference,
controller mapping or user data is changed.

Three native macOS regressions cover the capture ceiling, smaller/fractional
source bounds and invalid source geometry. Static analysis, **868 Flutter tests**
(one existing Linux-only skip), **24 focused remote/package cases**, and all
**14 native macOS XCTest cases** pass. The four installed Android theme cases
also pass. Evidence remains under
`.tool-cache/research/remote-webrtc/quality-20261126/`.

The current [universal macOS preview](build/releases/Broomm-macOS-remote-screen.zip)
is **0.1.31-dev / 1223**, application revision `b58f479`, **38,704,044 bytes**,
SHA-256 `22bd4504104bd93f7c80040a6f4dd4cce4b200f5884f018e6d252b9d63a7a64c`.
ZIP integrity, source/fresh-extracted deep/strict/all-architecture signatures,
all nine universal Mach-O payloads and exact bridge readbacks verify. This is
the restored normal application entry point, not the development media fixture.

Android CI **0.1.31-pr21.45838385979 / code 1214**, PR merge `14a6a49`, matches
the application tree at `b58f479`. Its APK is **101,316,415 bytes**, SHA-256
`4117939f8b0c93f56eb89299f091e96d25ffa1223e2bd3e30ed9467d50cab1ae`.
The retained-key [Galaxy update](build/releases/Broomm-0.1.31-pr21.45838385979-galaxy-preview.apk)
is **101,331,602 bytes**, SHA-256
`16d5f3f7adc5da3d0523cefca7ef340ef5405f24233e1ef383b0afac91f5006a`.
All 181 non-signature payload entries match CI. `adb install -r` upgrades
**1212 → 1214**, preserves UID/data, confirms both networking permissions granted,
and verifies exact installed APK readback and successful startup. The installed
native focus probe passes all four cases; its temporary device file is removed.
All five packages and Linux checks pass in source CI run **45838385979**.
The same five Windows file-in-use cleanup failures remain; native macOS CI
passes and its broader Flutter job is still in progress. Records are under
`.tool-cache/remote-screen-tablet/webrtc-quality/` and the quality evidence root.

The owner then runs Mac **1223** with Android **1214**. Live reports confirm
**2456×1842 H.264**, VideoToolbox encoding and Qualcomm hardware decoding.
Receive intervals reach **57.8 fps**, but vary down to 2.6 fps during intervals
with fewer capture updates; one SurfaceFlinger sample is 5.01 fps. Those counters
are not described as constant 60 fps, distinct animated-game FPS, or latency.
The owner separately confirms the picture is **way better**, movement remains
**smooth during active animation**, and keyboard/controller navigation leaves
the outer green border **gone**. This is owner-performed melonDS/tablet visual
and focus acceptance; other clients, Azahar gameplay and latency remain separate.

## Android WebRTC network-monitor crash — 2026-11-26

Galaxy SM-X800 / Android 16 / Broomm build 1210 records three native SIGABRT
exits at **13:28:17, 13:28:29 and 13:28:43 UTC**. Each process reports the same
`SecurityException`: `ConnectivityService` denies `ACCESS_NETWORK_STATE` in
WebRTC's `NetworkMonitorAutoDetect`, then the JNI exception check aborts the
network thread. This occurs when media negotiation starts network monitoring;
it is not evidence of a decoder, resolution or frame-rate failure.

The application manifest now declares `ACCESS_NETWORK_STATE` and
`CHANGE_NETWORK_STATE`, as required by the pinned plugin's Android integration.
The release packager reads the final merged APK's permissions using the existing
SDK's AAPT2 and refuses missing or API-capped WebRTC network permissions before
publication. Three regressions cover complete declarations, either missing
network permission, and a declaration restricted to old Android versions.
All **24 focused remote/package cases**, **868 total Flutter tests** (one existing
Linux-only skip), and static analysis pass. All five source-revision packages
pass in CI run **45830363217**, including the new actual-APK permission check.
Linux checks pass. The same five Windows fixture directory-cleanup failures
remain; the independent macOS test jobs are in progress.

The corrected Android CI artifact is **0.1.31-pr21.45830363217 / code 1212**,
PR merge `09b0a5e`, verified to match feature revision `be9a5ad`.
Its APK is **101,316,071 bytes**, SHA-256
`baf36da011e55357381e2c51df5eb7e48ac58d3da6d90cbaeec9e1170ce3e071`.
The retained-key [Galaxy update](build/releases/Broomm-0.1.31-pr21.45830363217-galaxy-preview.apk)
is **101,331,602 bytes**, SHA-256
`d7594f0ca4d6f4f8be465b7b3e25972b3296e482dcacdac7402d3300639e9c71`.
Its signature verifies; all 181 non-signature payload entries match CI.
`adb install -r` upgrades the Galaxy from **1210 to 1212**, preserving UID/app
data. Installed APK readback matches and Android reports both new permissions
as **granted**. MainActivity launches and remains alive without an observed
fatal startup error. Subsequent hardware reception and owner visual checks are
recorded above; startup alone did not establish those results. Records are under
`.tool-cache/remote-screen-tablet/webrtc-network/`.

The [permission-correction macOS preview](build/releases/Broomm-macOS-remote-screen-1222.zip)
is **0.1.31-dev / 1222**, from application revision `be9a5ad`, **38,702,883 bytes**,
SHA-256 `e285b64f701e6cb4d3b0ef3ff3419e559b7a4c9f0be2dfd89a6ef06de5236aa3`.
Source/fresh-extracted deep, strict, all-architecture signatures, ZIP integrity,
exact bridge readbacks and all nine universal Mach-O payloads verify. This
Android-only correction does not require changing the running WebRTC Mac host.

Original crash/process/exit reports remain in the private
`.tool-cache/research/remote-webrtc/android-crash-20261126/` evidence directory.
The build/startup checks recorded below did not exercise Android media, and
therefore did not establish successful tablet reception.

## Approved WebRTC video prototype — 2026-11-25

The owner selected **flutter_webrtc** after the cross-platform comparison. The
plugin is pinned to **1.6.3**, with the full Dart dependency lock committed.
Signaling is negotiated over the existing authenticated Broomm LAN connection;
its separate message kind is limited to 64 KiB without increasing the 2 KiB
control or 1 MiB legacy JPEG limits. Controls/touch, discovery, history, session
supervision and window identity stay with Broomm. Peers without the capability
retain JPEG. A failed media peer leaves controls connected and offers retry.

The macOS adapter registers a video-only source through the pinned plugin's
engine-scoped native hooks. Existing verified/cropped ScreenCaptureKit buffers
feed that source directly at **1440×1080 / up to 60 fps**. New clients use a
native WebRTC texture instead of per-frame Dart JPEG decoding. H.264 is preferred
with other negotiated codecs retained. Media queues, setup messages, startup,
statistics and teardown are bounded; old session IDs and late native acquisitions
cannot replace the current stream. Structured telemetry omits SDP/ICE credentials.

The first real native Flutter check passed using a copied melonDS installation,
the private fixture ROM and a new isolated profile: **1440×1080 H.264**, sender
and receiver **VideoToolbox**, **54.8–56.8 fps** in the measured loopback windows,
zero reported drops/loss. This is a native macOS sender/receiver check, not tablet
Wi-Fi acceptance. All **21 focused remote regressions** pass. After the discovery
correction below, the complete local Flutter run passes **865 tests**, with one
existing Linux-only skip. Earlier complete logs retain an intermittent Astris
application-identity failure and missing SDK headers; the latter were corrected
by selecting the approved Apple SDK in the child test environment. Neither
failure was hidden by changed assertions, skips or increased timeouts.

All **11 native macOS XCTest cases** also pass, with zero failures/skips. The
final media fixture receives **57.0–57.4 fps** at 1440×1080 using VideoToolbox
on both sides, with no reported loss/drop. CI run **45550187927** packages all
five targets and passes native macOS XCTest plus Windows/Linux corrupt-cache
checks. Its earlier Linux package rejection exposed an unused `libdartjni.so`
requiring a JVM, introduced by the latest Android path-provider dependency.
Pinning compatible **2.2.23** removes JNI from the resolved desktop graph;
the corrected Linux packages pass their native dependency checks.

That run's macOS Flutter checks exposed an asynchronous UDP discovery error
(`No route to host`) escaping the manual-address fallback. Discovery now handles
socket-stream errors, preserves an authenticated TCP connection when advertising
fails, and ignores queued errors from replaced searches. Three deterministic
regressions cover these boundaries. Static analysis and the new complete local
run pass. CI run **45552737250** also packages all five current targets and passes
native macOS XCTest, macOS/Linux checks, and native Windows/Linux package guards.
The discovery failure is absent from that run. Windows checks still report five
unchanged temporary-directory cleanup failures involving open files; those are
not media or native-package failures.

Native source/archive hashes, Android Gradle verification and bundled upstream
license notices accompany the dependency. Windows/Linux native downloads gain
hash verification, a cross-process CMake cache lock and refusal of damaged
cache state; native corruption checks run after packaging. Tablet Wi-Fi/visual
acceptance remains pending. Evidence is under
`.tool-cache/research/remote-webrtc/`.

The first verified [universal WebRTC preview](build/releases/Broomm-macOS-remote-screen-1221.zip)
is **0.1.31-dev / 1221**, from application revision `c36ecfa`, **38,702,879 bytes**,
SHA-256 `dfda2c1fa3a539e70a76ebf2687e3e19acac4d42f8479e2ead6eebcd1a592431`.
ZIP integrity, source/fresh-extraction deep, strict, all-architecture signatures,
exact bridge readbacks and all nine universal Mach-O binaries verify. It retains
production Application Support storage and ad-hoc signing. The following
historical package records predate this change.

The matching Android CI artifact is **0.1.31-pr21.45552737250 / code 1210**,
from PR merge `8d179b4`, whose application tree matches `c36ecfa`. Its verified
CI APK is **101,316,011 bytes**, SHA-256
`c5d04f8821729d685e4b8c474348f3f47123d0d1bdf1c210632e2236973d8720`.
The locally signed [Galaxy update](build/releases/Broomm-0.1.31-pr21.45552737250-galaxy-preview.apk)
is **101,331,602 bytes**, SHA-256
`a0a54b8363c139847ec401380f186e4f705d9338c681e453bd9d90d70098cc93`.
Its retained preview certificate verifies; all **181 non-signature payload
entries** match CI. `adb install -r` upgrades Samsung SM-X800 / Android 16
from code 1202 to **1210**, preserving the application UID and data. Installed
APK readback matches, MainActivity launches and remains alive, and its scoped
startup log shows no fatal error. No uninstall/reset or owner progress change
was performed. Records are under `.tool-cache/remote-screen-tablet/webrtc-discovery/`.
Actual tablet hardware decoding, Wi-Fi frame rate and owner image-quality
acceptance require connecting it to Mac build 1221 and launching a game.

## Live tablet sharpness and frame-rate investigation — 2026-11-25

The owner started melonDS on macOS build **1218** with the Galaxy SM-X800 /
Android 16 / client build **1202**. Live read-only diagnostics confirm an actual
LAN connection (`en0` to `wlan0`). Across the initial 3m46s reporting window,
capture averages **54.02 fps**, sending **53.82**, client receive **53.35** and
decode **50.78**, with zero decode errors. The lowest client decode interval
is **23.3 fps**; more recent intervals average **54.25**. Socket writes average
**0.28 ms** with no sustained backpressure. Actual SurfaceView presentation
samples measure **55–57 fps**, including repeated **33.4 ms** intervals. These
are frame-rate/throughput measurements; the owner has not tested input/video
latency and this investigation does not establish it.

The owner describes low overall detail/softness, without compression artifacts,
and a sharper image in the Mac window. Both capture and client decoding are
hard-capped at **640×480**, enlarged over the tablet's **2800×1752** surface.
That limitation motivated the approved WebRTC prototype above. A JPEG experiment
measures **5.27 ms / 261,711 bytes** at 1280×960 versus
**1.73 ms / 65,573 bytes** at 640×480, both quality 0.75. Increasing resolution
without checking decode/presentation could worsen frame rate.

The [live investigation and alternatives](docs/remote-screen.md#live-image-quality-and-frame-rate--25-november-2026)
distinguish measured behavior, image-quality requirements and a proposed
higher-resolution system-codec/external-texture milestone. That investigation
introduced no new codec/runtime, dependency or application behavior; the owner
subsequently selected the WebRTC prototype recorded above.
Evidence is under `.tool-cache/research/remote-stream/live-20261125/`; the
packages described in that evidence predate WebRTC. Image sharpness and
consistent frame-rate acceptance are still open.

## Remote video stall, frame pacing and primary focus — 2026-11-24

The owner reported an active melonDS caption with no image after initially
working, the secondary appearing in front, and choppy video. The host logs
contained stream starts and expected capture failures on emulator exit, but no
frame-rate/progress metrics. A controlled TCP regression reproduces a lost-frame
race: stream-start status clears an image before painting, and the old host then
waits indefinitely for its missing render acknowledgement.

Video now advances after a bounded socket write, independently of client
painting. The client completes one decode with one replaceable pending JPEG,
drops superseded pending frames and avoids Flutter's global ImageCache. Native
capture targets up to 60 fps. Capture generations reject old frames/errors/
credits, and cancellation detaches the previous native handle before awaiting
stop. Active status requires a real frame and preserves it; a no-frame watchdog
leaves controller input connected and shows a retry action. The version-1 JPEG
wire format and old-host acknowledgement compatibility are retained.
Five-second logs separate capture/encoding, socket throughput and client
receive/decode rates, including idle/blank/suspended frames and decode failures.

The encoder benchmark retained the current encoder: **1.61 ms mean / 2.09 ms
p95**, versus **2.07 / 2.30 ms** for direct CoreImage JPEG. A real-TCP comparison
with a controlled 40 ms paint delay improved **14.98 → 29.97 fps** at the same
33 ms source interval; a 16 ms source interval delivered **62.28 fps**. This is
a controlled loopback result, not a measured tablet/Wi-Fi frame rate.

Primary presentation now selects the pinned Qt root window, reconciles its
raise/activate state with Cocoa's key window and reasserts ordering after later
secondary raises. Actual melonDS checks verify visible primary/secondary IDs
at launch, after a controlled secondary raise and after relaunch. The initial
test incorrectly inferred z-order from the all-window inventory; it now uses
Apple's explicitly ordered visible-window list. A real Qt menu focus/close
SIGBUS in PCRE JIT was also caught. Only the remote melonDS child disables Qt's
regex JIT using its documented environment switch; the DS recompiler and
machine-wide environment are unchanged.

Static analysis, **859 macOS-hosted Flutter tests** (one existing Linux-only
skip), **15 focused remote checks**, and ordinary plus independent ASan/UBSan
native input/window checks pass. All **11 native macOS XCTest cases** also pass
with zero skips; both app and test targets compiled. The real melonDS fixture uses copied immutable
installation/ROM data and fresh saves under the source/session leases. Its
normal/remote/relaunch cases pass touch readback, primary ordering and hidden
shutdown in **532, 611 and 567 ms**. Diagnostics and benchmark data are under
`.tool-cache/research/remote-stream/`; private native fixture diagnostics remain
under `.tool-cache/research/remote-followup/native-*`. Revised capture/render
behavior and actual Wi-Fi FPS still need owner device acceptance. The tablet
was unavailable to ADB while these checks ran.

The current [universal macOS preview](build/releases/Broomm-macOS-remote-screen.zip)
is **0.1.31-dev / 1218**, **24,690,424 bytes**, SHA-256
`2ff5eda699ec5ede158053eecfbce51b0755d9ec31d5a395e0b054cd562799c8`.
The source/fresh-extracted deep, strict, all-architecture signatures, ZIP
integrity and bundled bridge hashes verify. All seven Mach-O payloads retain
ARM64 and x86_64. This is the same portable ad-hoc distribution using production
Application Support and disabled development self-installation. No dependency,
OS service, global setting, user emulator profile or live save was changed.

The matching Android build is `0.1.31-pr21.45511798437`, version `0.1.31` /
code **1202**. Its CI artifact digest, metadata, ARM64 ELF and merge provenance
verify against feature commit `16e9443`; subsequent changes are documentation
and test formatting only. The locally signed
[Galaxy update](build/releases/Broomm-0.1.31-pr21.45511798437-galaxy-preview.apk)
is **65,453,741 bytes**, SHA-256
`39d57470720141025509717494a50163b80a704e24b85364f0b93da25e86894e`.
Its signature matches the retained preview certificate installed on the tablet,
and all **171 non-signature ZIP entries** match the CI APK. On **25 November**,
the owner reconnected Samsung SM-X800 / Android 16 / serial `R52T406ZH6F`.
`adb install -r` upgraded code 1197 to **1202**, preserving the application UID
and app data. Installed APK readback matches the signed preview's SHA-256.
MainActivity launches successfully and remains alive; its scoped startup log
has no observed fatal exception. No host server or melonDS game was running
during installation. Actual Wi-Fi frame delivery remains pending an owner-started
host/client gameplay session. Verification records are under
`.tool-cache/remote-screen-tablet/stream/`.

The runtime-source CI build packages all five targets and its native macOS job
passes. Windows checks still report file-in-use failures during temporary test
directory cleanup in unchanged artwork, shell and version tests. Linux stopped
on an overlong test annotation; that formatting issue is corrected in `b72b057`
and the complete local formatting check passes. The follow-up cross-platform
checks remain in progress; this delivery does not claim a green full CI run.

## LAN remote screen preview — 2026-11-24

The owner's Remote screen flow is implemented inside Broomm on branch
`codex/remote-screen`. Home has the labeled shortcut after Emulator Settings.
The two roles expose host information and client connection, discovery and
recent-host entry. The macOS server starts with the application and remains
available through onboarding, Home and gameplay. A connection code gates one
remote screen. The client can enter from onboarding without a RomM account.

The shared Dart connection uses bounded TCP messages, UDP discovery, heartbeat,
sender-relative monotonic input expiry, and bounded writes. Client state includes
both sticks, triggers and positional buttons from Android, macOS, Windows and
Linux readers. macOS delivers supported gameplay input through a private Unix
socket into the emulator's own SDL2 runtime. An expired source disconnects and
follows the existing pause/pairing path. No host controller driver is required.

With a client connected before launch, melonDS and Azahar prepare separate
windows. ScreenCaptureKit verifies the supervised child's process identity and
captures its unique secondary window. Native JPEG encoding waits for client
render acknowledgements. A durable journal restores the temporary layout keys
after writer exit or before the next session, preserving unrelated preferences.
The initial host scope is macOS. Linux and Windows hosting follow later, and
Android hosting remains deferred.

The preview uses an unencrypted LAN connection with a persistent installation
code, explained on the connection screen. It supports one source controller,
requires connecting before game launch, and matches Azahar's English secondary
window title. melonDS now forwards single touch; Azahar touch and audio remain
later capabilities. The tablet video fills its available viewport, and remote
melonDS maximizes both windows while keeping the primary above the secondary.
Capture crops to the game area and follows geometry changes. Temporary geometry
and screen preferences are restored after confirmed exit. Shutdown invokes the
pinned primary frontend close action even while its AppKit windows are hidden. The
[walkthrough](README.md#remote-screen-preview) and [implementation record](docs/remote-screen.md)
include prerequisites, data locations, effects, recovery and verification limits.

Static analysis and **854 macOS-hosted Flutter tests** pass, with the existing
Linux-only test skipped. The 10 remote regressions cover full viewport fitting,
letterboxes, drag/cancel/multitouch, focus loss, authenticated touch delivery,
persistence, stale inputs, transport bounds and layout recovery. Ordinary and
independent ASan/UBSan native fixtures pass for input and window behavior. Both
native bridge architectures and the universal macOS application build.

The owner accepted video and controller forwarding from the Mac to the Galaxy
tablet on the original preview and reported the four follow-up defects.
A real melonDS 1.1 ARM64 integration check now uses a copied verified installation
and ROM with fresh private saves. Normal and two remote sessions close with
all AppKit windows invisible in **503, 639 and 500 ms**, and both remote sessions
read back native frontend touch coordinates, release and pause clearing. The
published game crop is **1228×921**, without chrome or letterboxing. Diagnostics
are in `.tool-cache/remote-followup-*.log` and
`.tool-cache/research/remote-followup/`. The earlier native test harness's external
hide request was rejected; a test-only in-process orderOut action establishes
the exact invisible-window precondition. WindowServer's fading snapshot is not
used as AppKit visibility evidence.

Revised tablet touch/gameplay and cropped streaming need owner acceptance.
Azahar gameplay, permission/renderer scenarios, latency/bandwidth measurements,
and native Windows/Linux client checks remain pending. See the
[verification details](docs/remote-screen.md#verification).

The earlier macOS preview was `0.1.31-dev` (1217), **24,655,656 bytes**, with SHA-256
`b6d9f4206d1676df37bee26d5bb57a48dc230a3040d72eb331fa0df62ec66830`.
Archive integrity and source/fresh-extraction deep, strict, all-architecture
signatures pass. All seven Mach-O payloads contain ARM64 and x86_64. Local
packaging refreshes the App.framework and outer ad-hoc signatures after the
incremental Flutter build. This portable build uses production Application
Support storage, disabled development self-installation and ad-hoc signing.


The [Android artifact](https://github.com/Broomm/broomm/actions/runs/45454442404/artifacts/14949338909)
is `0.1.31-pr21.45454442404`, Android version `0.1.31` / code **1197**,
**65,423,662 bytes**, SHA-256
`069bbe8865c9a2ff9926c1ed70629ac0143b2d068fee7521c96f251e10d46142`.
Artifact digest, metadata, ARM64 ELF and PR-merge provenance verify. Its merge
has no tree differences from feature commit `e7613a4`; the following commit
only scopes the native-host regression to macOS. The APK is retained at
`.tool-cache/remote-screen-tablet/followup/`. After the owner reconnected USB,
ADB recognized Samsung SM-X800 serial `R52T406ZH6F`. The update attempt then
failed with **INSTALL_FAILED_UPDATE_INCOMPATIBLE**. Installed code 1196's APK
readback matches the previous CI hash; its certificate is
`beae935700e1da02ccc41e0c372090c73cab92129065c9c94465865f416de0eb`,
while CI code 1197 uses
`43b6ab0e68806b815e864ff57b1a263bdcb777116d580f185d719cbccdb6a007`.
The PR workflow generates a runner-local debug key and has not retained the
old private key here. The installed target-36 release is not debuggable;
normal ADB access/backup cannot preserve its private data for a key change.

A Galaxy-specific retained preview key is now stored privately under
`.tool-cache/galaxy-preview-signing/`. The installed
[Galaxy APK](build/releases/Broomm-0.1.31-pr21.45454442404-galaxy-preview.apk)
is **65,437,357 bytes**, SHA-256
`59ad7ccf99a5f287a6b85c442a7870422e5552198b8280d6fc7a7cf39ef7da7f`,
with certificate
`8257ad3968f5642b7dc6aaf3a7ad9180d0374836209ba3b1207f23daa162eeb6`.
Its signature verifies and all **171 non-signature APK payload entries** match
CI. The owner explicitly approved the one-time uninstall and erasure of
Broomm app data. ADB uninstall and installation succeeded on the Galaxy tablet
running Android 16. Package readback confirms **0.1.31 / code 1197**, and the
installed APK hash matches the local Galaxy package above. A cold launch of
`app.broomm.broomm/.MainActivity` returned `Status: ok` in **528 ms**; scoped
startup logs contained no fatal Android or unhandled Flutter exception. The
owner must reconnect Remote screen because the prior app data was reset.
Revised stream/touch gameplay acceptance remains owner-performed and pending.
Subsequent Galaxy preview updates should use the retained key and ordinary
`install -r`. No private signing key/password is committed or included in
evidence records. The CI APK and production/release signing remain unchanged.

CI run `45454442404` built Android, universal macOS, Windows and both Linux
architectures and passed native macOS checks. Its Linux/Windows shared tests
included the macOS-only host regression before the platform annotation; that
scope is corrected in `8d8ac2d`. Windows additionally reports file-in-use errors
in temporary-directory teardown in game_versions, home_artwork_widget and
shell_widget tests. Those failures are retained in
`.tool-cache/remote-followup-windows-ci.log` and are not corrected here.
The subsequent CI run remains separate from the verified local results.

## Ortholinear keyboard and ambient Home artwork — 2026-11-19

All five keyboard rows now share a 14-column grid. Both Shift keys span two
columns, as requested; the remaining controls use whole-column spans. Explicit
directional navigation retains the entry column through wide controls such as
Space, with adjacent-key Left/Right movement and bounded edges. Focus nodes
survive Shift/Caps relabeling, rapid repeated input and resizing. Existing
editing, Unicode, clipboard and controller shortcuts are retained.

Home heroes begin against the left edge. Horizontally overflowing artwork
pauses for three seconds, eases right over 20 seconds, pauses for three seconds,
then returns over 20 seconds. Fitting artwork stays still. Reduced motion
holds the left crop; hidden or muted rendering pauses the current position.
New selections restart at the left. A dedicated image boundary and 50 ms
on-demand clock update the background without rebuilding the page. Metadata
inspection releases its image reference/listener after the first frame.
The approved circle focus renderer remains unchanged. No dependency, native
adapter, emulator configuration or save workflow changed.

See the [design](docs/navigation-and-motion.md#ortholinear-keyboard-and-home-artwork-movement--2026-11-19)
and [walkthrough](README.md#verify-keyboardcontroller-navigation-and-motion).

Static analysis, **844 macOS-hosted Flutter tests** and **two offscreen
renderer fixtures** passed, with the existing Linux-only launcher case skipped.
Six added regressions check desktop/compact column geometry and Shift widths,
wide-key navigation, rapid/shifted/resized input, both pan directions/pauses,
pixel crop changes without page rebuilds, hidden/muted/reduced motion, selection
reset, fitting art, image failure and resize. Full Home screenshots assert the
right crop; desktop and narrow keyboard frames were inspected. The owner
accepted build 1215 and requested publication. Other-host native execution
remains pending. Logs and frames are under
`.tool-cache/research/keyboard-and-hero/`.

The [universal macOS preview](build/releases/Broomm-macOS-keyboard-hero.zip)
is `0.1.29-dev` (1215), **24,474,934 bytes**, with SHA-256
`ac7d70f6b7eca702f1e24526e47e0e7a5061a94086342d01c1d21785ad0f9813`.
ZIP integrity, source/extracted signatures, both architectures, setup assets
and bundled bridges passed verification. The [verification record](docs/keyboard-and-home-motion.json)
identifies the tested sources and retained diagnostics.

## Circle focus transition — 2026-11-19

The owner selected a simpler native outline: shrink toward a small hollow
circle while moving to the destination center, then expand into its outline.
Arrival interrupts shrinking immediately; another focus change interrupts
expansion and shrinks from the current visible pose. The foreground layer,
rotating mint/teal gradient, live scroll/resize tracking and reduced motion
remain. Point sampling, Bezier contours, split routes and pinch logic were
removed, along with their obsolete algorithm tests and proposal document.
The [history](docs/research/focus-motion-history.md) retains prior-build evidence.

The moving shape is a native `RRect` throughout. Shrinking takes up to 160 ms
toward a 16-point circle; arrival starts a 140 ms transition into the target
from its current size. Center travel eases over 90–360 ms and carries bounded
incoming speed. Both layout anchors stay live, including offscreen sources;
interrupted poses follow their control's origin and UI scale. Delayed frames
catch up the movement and expansion clocks. No dependency, native adapter,
emulator configuration or save workflow changed. The [design](docs/navigation-and-motion.md#circle-focus-outline-and-living-gradient--2026-11-19)
and [walkthrough](README.md#verify-keyboardcontroller-navigation-and-motion)
describe current behavior.

Static analysis, **838 macOS-hosted Flutter tests** and **three offscreen
renderer fixtures** passed, with the existing Linux-only launcher case skipped.
The 16 focused checks cover the hollow circle and constant stroke, concurrent
shrink/movement, early arrival, retargeting during expansion, repeated rapid
targets, delayed frames, coincident centers, live scroll/resize/scale, removed
sources, directional pacing, lifecycle/reduced motion, layering and input
transparency. Inspected frames show actual Home/Store scrolling, keyboard
motion and a redirect during expansion. The owner subsequently confirmed build
1214 works perfectly and selected it for retention. Other-host native execution
remains pending. Logs and frames are under
`.tool-cache/research/focus-circle/`.

The [universal macOS preview](build/releases/Broomm-macOS-circle-focus.zip)
is `0.1.29-dev` (1214), **24,453,570 bytes**, with SHA-256
`81ffd30279f9386e9fb2d7ef745bf1acbe47920d878ae65032208cfb496f918e`.
ZIP integrity, source/extracted signatures, both architectures, setup assets
and bundled bridges passed verification. The [verification record](docs/focus-circle.json)
identifies the current sources, cleanup and logs.

## Android launch and return confirmation — 2026-11-18

Android Play, return, and recovery use one Yes/No dialog when closure is
unverified. Startup checks the selected package before preparing saves. On
rooted Android, Yes issues the stop for that package and continues once the
Android command succeeds. The native save routes can use Android's stopped
package state without requiring an emulator exit history. On standard Android,
Yes confirms the player's own closure. No goes to Home and retains a pending
session after play, with an attention badge on the matching profile's game.
Native file identity, locking, and save readback remain part of the transaction.

The owner confirmed the Android launch and return flow worked on GammaOS
with PR #20 build 1192. Static analysis and 170 focused Flutter tests passed.
The Kotlin bridge and two DuckStation device fixtures compiled. The tests cover accepting a force-stop
when later lifecycle evidence is unavailable, declining before save
preparation, and the Home warning persisting through a deferred sync. The
[walkthrough](docs/android-installation-and-saves.md#session-and-cloud-behavior)
describes how to exercise both choices and retry an unfinished session.

The [universal macOS preview](build/releases/Broomm-macOS-android-close-flow.zip)
is `0.1.29-dev` (1207), **24,427,258 bytes**, with SHA-256
`c115bd4fdeaf2ba611531bb343f8d2c76d6d64e4da52261be8229367e2a1043f`.
ZIP integrity, source and extracted signatures, both architectures, setup
assets, and bundled bridges passed verification.

## Rooted shared ARMSX2 path correction

On GammaOS Android 14, build 1189 completed ARMSX2's first-run setup and
installed a PS2 session. On return, the rooted shared-folder adapter rejected
the configured `mcd001.ps2` spelling. Android canonicalized it to the listed
`Mcd001.ps2`, and both resolved to the same regular file and inode. The
installed session journal and both cards remained present.

The adapter checks each path component with `lstat` and retains its existing
regular-file and inode checks for card name resolution. The Kotlin bridge and
115 focused Flutter tests passed. On the same device, the native regression
fixture passed casefolded name and file reads, missing-file handling, and
symlink refusal. A read-only check through the corrected adapter resolved the
actual pending session's card. Packaged save recovery remains unverified.
See the [recovery walkthrough](docs/android-armsx2-root.md#play-and-recovery).

The [universal macOS preview](build/releases/Broomm-macOS-android-shared-path.zip)
is `0.1.27-dev` (1206), **24,417,968 bytes**, with SHA-256
`82b085a5db0222144e03934f59c2fa1a6d4077a30329a58911ea55240823ab83`.
ZIP integrity, source and extracted signatures, both architectures, setup
assets, and bundled bridges passed verification.

## Android emulator preparation before installation

Setup checks Android APK-install permission, prepares supported shared folders,
then hands off to Android’s installer. ARMSX2 gets a checksum-verified RomM BIOS
in `Broomm/ARMSX2/Broomm BIOS` before handoff. Azahar, Citra MMJ, melonDS,
PPSSPP and DuckStation prepare their known shared directories with root.
The reviewed ARMSX2, Azahar, Citra MMJ and melonDS builds can verify and use
the prepared directory via Broomm’s root service when the emulator is closed.
Their native first-run choices remain in each emulator. PPSSPP, DuckStation,
Dolphin, Eden and RetroArch retain their existing package-specific paths.
Custom folders and unsupported builds use Android’s folder grant. Without
root, setup can reuse a grant made before installation.

Static analysis, 76 focused Flutter tests and Android Kotlin compilation
passed. On GammaOS Android 14, a disposable fixture exercised the production
folder creation, exclusive BIOS publication, repeat protection, and save
publication, listing, capture and removal. It used synthetic bytes and
removed its test files. A packaged Android first-run test is pending.

The [universal macOS preview](build/releases/Broomm-macOS-android-preinstall.zip)
is `0.1.27-dev` (1205), **24,417,939 bytes**, with SHA-256
`78464112f013ae14d437c1480b50e44c36b64fbd44d9b5bb247c5eacc855cc45`.
ZIP integrity, source and extracted signatures, both architectures, setup
assets, and bundled bridges passed verification.

## Shared ARMSX2 card filename recovery — 2026-11-13

The owner confirmed that PR #19 build 1187 completed ARMSX2 setup and launched
a PS2 game on GammaOS Android 14. After exit, Broomm rejected its installed
save journal. ARMSX2 had changed the INI slot names from `Mcd001.ps2` and
`Mcd002.ps2` to lowercase. Android still enumerated the original filenames,
and both spellings opened the same files on the device. The journal and both
working cards remained present.

Shared ARMSX2 plans use the provider's listed spelling after checking both
spellings refer to the same file. The check leaves unrelated case variants on
case-sensitive storage outside the plan and rejects ambiguous slots. Existing
transactions can retain their exact journal keys. Recovery still requires the
original profile and folder grant, and the emulator must be closed.

Static analysis, 37 focused Flutter tests and the Android Kotlin bridge
compile passed. The regressions cover finishing an installed transaction
after a case change, refusing slots that alias one card, and excluding a
separate case variant. The running device's provider and backing filesystem
were checked read-only. A new APK and an on-device sync of the pending session
remain unverified.

The [universal macOS preview](build/releases/Broomm-macOS-android-card-recovery.zip)
is `0.1.27-dev` (1204), **24,417,940 bytes**, with SHA-256
`5216356daa601284ab75d2c6d28cd2375e91c822065ec6c66f11f7ef1447b6a9`.
ZIP integrity, source and extracted signatures, both architectures, setup
assets, and bundled bridges passed verification.

## Android ARMSX2 first-run BIOS import — 2026-11-13

Read-only inspection of the GammaOS Android 14 device found Broomm build 1185,
the pinned ARMSX2 2.9.2 legacy ARM64 APK, and an empty custom `Broom/ARMSX2`
data folder. The private ARMSX2 media directory carried a generic SELinux
label, which fails the existing rooted firmware destination check. ARMSX2's
wizard imports a BIOS before completing setup. PPSSPP's log and private
`PSP/SAVEDATA` directory confirmed that it had connected through App Private
Data, which does not use `Broomm/PPSSPP`.

Shared ARMSX2 setup now prepares the default folder when root access can
create it. Players can keep an existing folder and grant it before ARMSX2
finishes setup. **Prepare BIOS from RomM** stages the verified firmware in
its `Broomm BIOS` subfolder for ARMSX2 to import. The grant stays available
in the dialog until ARMSX2 has written its native configuration and the
writability check succeeds. See the [setup walkthrough](docs/android-armsx2-root.md#shared-folder-and-bios-import).

Static analysis, 75 focused Flutter tests, and the Android Kotlin bridge
compile passed. The new setup regressions cover root-verification failure,
shared setup without root, and retry after a rejected BIOS checksum. Native
first-run BIOS import and a PS2 boot on GammaOS remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-android-emulator-setup.zip)
is `0.1.27-dev` (1203), **24,417,941 bytes**, with SHA-256
`c65e3e777d6ac53d648a0a78752bd481db71f0716bf4008d81cbed2ec239b23e`.
ZIP integrity, source and extracted signatures, both architectures, setup
assets, and bundled bridges passed verification.

## Pairing spacing and save-picker focus — 2026-11-13

Added space above and below the pairing cards, with smaller margins on
compact displays. The diagrams still fit within the available space.
When **Use existing save file** loads or refreshes a nonempty list, focus
moves to the newest available save and reveals it using the dialog's normal
focus scrolling. The existing loading and empty-list controls remain usable.

Static analysis and 42 focused tests passed. A delayed 24-save fixture in a
640×360 viewport verified that Enter opens the newest save's confirmation
after the list loads. The compact pairing tests passed with four Wii players.

The [universal macOS preview](build/releases/Broomm-macOS-pairing-picker-focus.zip)
is `0.1.27-dev` (1202), **24,417,937 bytes**, with SHA-256
`be9caf94b16684bebb82623b56f3f07938660bddd577857fabeb2514e05ef1cd`.
ZIP integrity, source and extracted signatures, both architectures,
setup assets, and bundled bridges passed verification.

## Pairing and existing-save picker usability — 2026-11-13

Fullscreen window-presentation failures are logged in the session log. Broomm
tries the overlay fallback without showing a visibility notice. Pause and
resume still use their existing acknowledgements.

The pairing screen fits the visible player cards and actions without
scrolling. It chooses rows and columns based on the available width and height.
Each controller diagram uses the space left by its card controls. When more
than one unassigned controller is available, **Choose a controller** opens a
separate device picker.

**Use existing save file** sorts all saves before pagination. It uses the
RomM modification time, then the creation time when the modification date is
missing or invalid. Undated saves go last and equal timestamps use descending
save IDs. The picker displays dates in the device's local time. Automatic
sync still selects BROOMM history by its existing version order.

Static analysis and 63 focused Flutter tests passed. The layout checks
included a 600×340 viewport, a 573×413 viewport with four Wii motion
controllers, and the controller lab. Save ordering covered mixed offsets,
missing and invalid timestamps, and equal timestamps. The overlay regression
forced a macOS visibility acknowledgement failure and checked the fallback.

The [universal macOS preview](build/releases/Broomm-macOS-pairing-save-picker.zip)
is `0.1.27-dev` (1201), **24,420,248 bytes**, with SHA-256
`30a322d18ade9023d660d6d7004d30b8ce5b32698f62211fc754d7310595b8b5`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets, and bundled bridges passed verification.

## Ryubing startup pause acknowledgement — 2026-11-13

Build 1199 sent one F5 press and release on fullscreen startup while Smash
Ultimate was loading shaders. The owner session kept reporting Running with
the input gate closed. The shader-cache load completed about 96 seconds after
the first F5 event, and no pause acknowledgement arrived.

The macOS bridge waits for the game window to be on the active Space and
ready for key input. If Ryubing still reports Running after an F5 press, the
bridge retries every three seconds for up to three minutes. A confirmed
pause stops retries and allows fullscreen handoff. At the startup deadline,
Broomm displays the recovery action and keeps controller input gated.

A disposable Ryubing 1.3.3 run on macOS 27.0.1 ARM64 missed the first F5
event, paused after the automatic retry, opened pairing, restored fullscreen,
and passed synthetic R3 + Select and normal close from the hidden menu.
Five AppKit fixtures, 44 focused Flutter tests, static analysis, and the
native pause tests under ASan/UBSan passed.

The [universal macOS preview](build/releases/Broomm-macOS-ryubing-startup-pause.zip)
is `0.1.27-dev` (1200), **24,454,861 bytes**, with SHA-256
`7dd0ae07c1dae4fa6be7e1e2a847121b6b71441876e0684ad87172b2bec8953b`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets, and the four bundled bridges passed verification.
The packaged SDL2 bridge passed the same native Ryubing round trip.

## Ryubing hidden-window pause readback — 2026-11-13

The owner reported a menu acknowledgement timeout on build 1198 after
Ryubing hid successfully. A pinned Ryubing 1.3.3 run with Super Smash Bros.
Ultimate reproduced the failure on macOS 27.0.1 ARM64. The game window's
title still showed `(Paused)` while hidden, but the bridge observed only
visible windows and stopped advancing the handoff when pause became unknown.

The bridge now reads pause state from the current Ryubing game window while
hidden, prefers that window over fullscreen auxiliary surfaces, and waits for
the pause hotkey to be released before changing Spaces. Close game resolves
the same hidden game window so Ryubing can shut down normally.

The isolated real-emulator check covered fullscreen startup pairing,
synthetic R3 + Select, return to fullscreen before enabling controller input,
and normal close from the hidden pause menu. The fixture needed a second
explicit startup pause request after the first F5 event went unacknowledged.
All five AppKit fixtures passed, including a handoff gated on the title of
the hidden game window. Static analysis and 40 focused Flutter tests passed.

The [universal macOS preview](build/releases/Broomm-macOS-ryubing-fullscreen.zip)
is `0.1.27-dev` (1199), **24,453,039 bytes**, with SHA-256
`8f87e334f48804d17f509b55043a1c44abe0cf22a085cff1bfa591a3bb56cd67`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets and the four bundled bridges passed verification.

## macOS emulator fullscreen handoff — 2026-11-12

The SDL2, SDL3 and Astris bridges share AppKit window detection and handoff.
On each confirmed pause, the bridge checks the current emulator window.
It leaves a native fullscreen Space before hiding the emulator. Borderless
fullscreen windows retain their display-sized geometry while hidden. Resume
restores and verifies the window's mode and activation before releasing the
controller gate. The launcher checks the executable, process birth and writer
lock before transferring activation. Ordinary windowed SDL sessions use the
shared overlay. Astris also hides its windowed presentation.

Native AppKit fixtures on macOS 27.0.1 ARM64 passed two fullscreen round
trips, a windowed launch followed by fullscreen during play, a borderless
round trip, and a round trip with a recreated AppKit window. They checked the
launcher window was key and rejected a stale process birth. DuckStation
0.1-12083-g00e299795 with Mega Man X4 passed startup pairing and synthetic
R3 + Select in a disposable profile. Its launcher regained focus and the
game returned to its original fullscreen display before the controller gate
reopened. Astris passed its Npad, face mapping and save round-trip regression.
Static analysis and 43 focused Flutter tests passed.

The local RetroArch and Ryubing fixtures stalled at their initial pause
acknowledgement, before the window switch. Physical input and the remaining
emulator and display combinations still need native acceptance.

The [universal macOS preview](build/releases/Broomm-macOS-fullscreen-handoff.zip)
is `0.1.27-dev` (1198), **24,450,197 bytes**, with SHA-256
`81a58259a7cacd3dce3bb161e995f89bf6e4f71c4dfde204ff41b77bceeb22c2`.
ZIP integrity, both signatures, all seven ARM64/x86_64 binaries, setup
assets and the four bundled bridges passed verification.

## Astris face button mapping — 2026-11-12

On build 1196, the owner reported that A in Broomm's pairing diagram registered
as B in Astris. The pinned Astris 1.0.32+2398e7c80 bridge passed positional
face indices straight through to an API that delivers Nintendo A/B/X/Y order
to the game. The bridge now translates all four face positions after applying
the player's selected orientation.

The native regression reads Player 1's FullKey samples in Astris's guest HID
memory. On macOS 27.0.1 ARM64, it reproduced the report with synthetic input in
a disposable Smash Ultimate profile. After the fix, A, B, X and Y matched the
pairing diagram in both orientations and each release returned to neutral.
Player attachment, disconnect and the save ZIP round trip also passed.
Static analysis and 39 focused tests passed. Physical 8BitDo input remains an
owner check in the [macOS walkthrough](README.md#macos-fullscreen-overlay-check).

The [universal macOS preview](build/releases/Broomm-macOS-astris-face-mapping.zip)
is `0.1.27-dev` (1197), **24,425,538 bytes**, with SHA-256
`aedaf6fcc9bc4b5d3da20fa909763e3e81665f61cab255ab15ccd4fad2fe5e95`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets and the bundled Astris bridge passed verification.

## Astris gameplay controller binding — 2026-11-12

On build 1195, the owner could pair an 8BitDo and resume into Smash Ultimate.
The bridge had a Player 1 route and the game repeatedly logged that no
compatible controllers were connected. Broomm supplied the virtual pad ID
under `id`. The pinned Astris options schema uses `controller_id` to match
the controller in emulated Npad. The private session configuration now uses
that field for each of its four routes.

The previous native button check read the virtual driver state. The native
smoke test now also checks the emulator's Npad attachment events for Player 1
alone, both assigned players, and Player 1 disconnect while Player 2 remains.
All three checks passed with Smash Ultimate in a disposable Astris profile,
alongside virtual button readback and the existing save ZIP round trip.
Static analysis and 37 focused tests passed. Physical controller gameplay
remains an on-screen check in the [macOS walkthrough](README.md#macos-fullscreen-overlay-check).

The [universal macOS preview](build/releases/Broomm-macOS-astris-controller-binding.zip)
is `0.1.27-dev` (1196), **24,425,360 bytes**, SHA-256
`e0d6fcb19f7aa5484aa83f06dd1e6d83f1ef9f6d5c45668f3777c6ab3aff6855`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets, and the bundled Astris bridge passed verification.

## Astris fullscreen window handoff — 2026-11-11

The owner confirmed that Astris launches after save recovery but build 1194
still leaves Broomm's pairing window out of view. The bridge reported ready
controller input and a paused game. A native fullscreen fixture reproduced
the failed application hide and failed cross-Space launcher activation.

The Astris bridge now temporarily exits native fullscreen, yields activation
and hides Astris after pause. Broomm verifies the native process and writer,
then presents its normal window on the active Space. Resume yields activation
back to the same verified process. Astris unhides, activates and restores the
same window to fullscreen if Broomm moved it out. The bridge acknowledges this
before the gameplay input gate opens. The transition uses runtime window APIs.
See [Apple's cooperative activation documentation](https://developer.apple.com/documentation/appkit/passing-control-from-one-app-to-another-with-cooperative-activation).

The production bridge window handlers passed two fullscreen round trips in
a native AppKit fixture on macOS 27.0.1. The launcher held its key window on
the active Space, and the fixture returned to native fullscreen each time.
Static analysis and 37 focused Dart/Flutter tests passed. The owner's paused Astris session
was left open. Real Astris on-screen and controller checks remain in the
[macOS walkthrough](README.md#macos-fullscreen-overlay-check).

The [universal macOS preview](build/releases/Broomm-macOS-astris-fullscreen-handoff.zip)
is `0.1.27-dev` (1195), **24,425,285 bytes**, SHA-256
`d7cfefd3dc3aa6ab61d1de1dcf25cb4005f67b3e283aeeb6f73cad2dcb099d00`.
ZIP integrity, source and extracted signatures, all seven ARM64/x86_64
binaries, setup assets and the rebuilt Astris bridge passed verification.

## Astris save recovery — 2026-11-11

Build 1193 finished Smash Ultimate's Astris initialization. The selected
emulator's private save directory had no payload files, while the shared
account/game record expected a nonempty save. All five files in the referenced
local recovery copy passed SHA-256 verification and matched the same profile's
working Ryubing files.

Launch and explicit sync now offer **Restore recovery copy** for the selected
emulator when working progress is missing. A verified pending local save takes
precedence over the last common copy. The journal rechecks that the destination
is empty, binds recovery to that emulator's save directories, and verifies
ordinary files after restore. Existing conflict and offline rules apply once the
working files are available. Background sync keeps the missing-save guard.

Static analysis and 33 focused tests passed, covering restoration after consent,
cancellation, offline pending progress, files that appear during confirmation,
and interrupted recovery followed by an emulator switch.

An isolated macOS run restored all five files byte for byte into an initialized
Astris profile, launched Smash Ultimate, resumed through the bridge and closed
normally. The cold-start fixture timed out before reaching recovery. The
successful run matches the owner's already-initialized profile. Fullscreen
overlay visibility still needs the [interactive check](README.md#macos-fullscreen-overlay-check).

The [universal macOS preview](build/releases/Broomm-macOS-astris-save-recovery.zip)
is `0.1.27-dev` (1194), **24,401,080 bytes**, SHA-256
`ce9c2fbd30c4e4aa7bc5cecbc15c74dc34948413e6c2eae6f0285af1b1f8dcfc`.
ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, and bundled setup assets passed verification.

## Astris Switch save initialization — 2026-11-11

The owner saw `FormatException: The Switch ROM changed during initialization`
on build 1192. Astris loaded the game, paused, and closed normally in the
private save initialization pass. Launch Services updated the ROM's last-opened
extended attribute and metadata change time during that pass. The payload
length and modification time stayed stable. Broomm had included the metadata
change time in its save binding and stopped before the gameplay launch.

Astris now binds the existing installation receipt to the file's device, inode,
creation time, size and nanosecond modification time. A same-size atomic
replacement with the same modification time still changes the binding. Older
Astris bindings are retained and a native initialization can establish the new
binding for existing games and saves. Ryubing and Eden keep their existing
binding format.

The macOS regression reproduced the exception with only the last-opened
attribute changed. Static analysis and 27 focused tests passed. A real Astris launch
with a disposable APFS clone of Smash Ultimate showed the same metadata change
and successfully published the title binding and round-tripped its native save
ZIP. This test exercised the emulator and bridge. Fullscreen overlay visibility
and input still need the [interactive check](README.md#macos-fullscreen-overlay-check).

The [universal macOS preview](build/releases/Broomm-macOS-astris-launch.zip)
is `0.1.27-dev` (1193), **24,396,992 bytes**, SHA-256
`7f88d1d1677e531e87a18707c0087ee6d0722993267169028ef11f9be6f22f20`.
ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, and bundled setup assets passed verification.

## macOS fullscreen overlay — 2026-11-11

On macOS 13 and later, the native runner applies AppKit's
`canJoinAllApplications` behavior while presenting Broomm's desktop game overlay.
AppKit can place an eligible overlay in another application's fullscreen Space.
The runner restores the normal managed window behavior on return to Home.
macOS 12 retains the existing overlay behavior. See
[Apple's window collection behavior documentation](https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct/canjoinallapplications).

Two native window tests passed on macOS 27.0.1 ARM64. They verify the
collection behavior during overlay presentation and after return, preservation
of the window frame and decorations, and repeated foreground rendering.

Astris was set and confirmed as the Switch default for the active RomM server.
The automated preview reached the saved server and then timed out accessing
sign-in storage. The owner later reached Astris, where save initialization
stopped the launch as described above. Once the save issues were resolved, the
owner confirmed this AppKit collection behavior still left the menu out of view
with Astris. The Astris-specific handoff is described above.

The [universal macOS preview](build/releases/Broomm-macOS-fullscreen-overlay.zip)
is `0.1.27-dev` (1192), **24,385,859 bytes**, SHA-256
`6ec6284ffe0340f3e9e47d7bbe2bace4449b1d6576ee5991ca8ac46a404a2dbb`.
ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Bottom-aligned Home actions — 2026-11-10

Play and Options align with the bottom of the game logo when Home places
them beside it. Static analysis, 802 Flutter tests and two offscreen
renderers passed on macOS 27.0.1, with one existing host-gated skip. The
Home widget test checks both relative heights and focus retention on
resize. Android, Linux and Windows interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-home-bottom-actions.zip)
is `0.1.26-dev` (1191), **24,385,674 bytes**, SHA-256
`58f3ac44a42ed25f5fad52120a8a4f8bc88175c49e10fc467bd2b281fe02039e`.
ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Home appearance and short-window layout — 2026-11-10

UI scale and Logo scale each include 50%. The five Logo spacing presets
persist with appearance settings. Default keeps the previous gap of
72 logical pixels when the title sits beside the tile and there is room.
The closer and farther presets change that gap in 20-point steps.

Home fits above the footer with horizontal navigation for shortcuts and the
game rail. The layout measures the artwork at its actual aspect ratio.
Play and Options move to the logo's right when the stacked layout is too
tall. Compact layouts can reduce the logo, spacing and tile sizes to keep
actions visible. Library retry remains reachable from the game rail.

Static analysis, 802 Flutter tests and both offscreen renderers passed on
macOS 27.0.1, with one existing host-gated skip. Checks cover preference
reload, each spacing preset, the 50% logo size, the short-window reflow,
controller focus across resizing and a long title with a library problem.
Both stacked and side-by-side Home previews were inspected. Native Android,
Windows and Linux interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-home-fit.zip)
is **24,388,577 bytes**, SHA-256
`ca48f995ddde01f532b819b4f7bf6c76870be17a496583f6802c0f107311ed3b`.
It is `0.1.26-dev` (1190), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Platform icon in Play and mint focus outline — 2026-11-10

Home puts the cached RomM illustration inside Play, to the left of the
label. It can appear for games without SteamGridDB logos. The platform
icon follows **Show artwork**. The logo, when available, shares the
selected tile's left edge with Play and Options.

The shared outline uses a mint-to-teal gradient. Three candidate palettes
were compared against the dark profile treatment and a mixed-color tile
background. The selected palette uses pale mint, seafoam, and teal while
retaining the 3.5-point stroke and 3-point gap.

Static analysis, 778 Flutter tests and two offscreen renderers passed on
macOS 27.0.1, with one existing host-gated skip. The widget checks include
Play with a logo, Play without a logo at 150% UI scale in a compact
window, and controller focus on the Play button. The rendered profile
picker and Home were inspected. Native Windows, Linux and Android
interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-play-and-focus.zip)
is **24,371,882 bytes**, SHA-256
`734960fbe7ba4a612834d830531e654e08aa20390fede7cc3b39dd63a48f3dc9`.
It is `0.1.25-dev` (1189), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## RomM platform icons on Home — 2026-11-10

Build 1188 placed the icon beside the game logo. The current Home layout
is documented above.

Verified game downloads schedule an optional background icon fetch from the
configured RomM server. Existing games with logos can fill the cache on
selection. Home puts the icon to the left of the game logo and aligns the
combined row with the selected tile and Play button. The server-scoped cache
works offline. The text badge covers missing, invalid and SVG-only assets.
The public PlayStation icon from the configured RomM instance matched the
tagged 5.4.0 asset byte for byte. See [the asset and cache contract](docs/home-artwork-and-deletion.md#romm-platform-illustrations).

Static analysis, 777 Flutter tests and the offscreen Home renderer passed on
macOS 27.0.1, with one existing host-gated skip. Regressions cover the public
asset request, malformed assets, offline cache reuse, server isolation, and
the icon's alignment beside the logo at desktop and compact widths. Native
Windows, Linux and Android rendering and the owner's Home walkthrough remain
to be verified.

The [universal macOS preview](build/releases/Broomm-macOS-platform-icons.zip)
is **24,368,398 bytes**, SHA-256
`9c9b782fdbb660cd4ec5bed031d15bde82efe53b3d8e7bbf1f481d8ace7f342e`.
It is `0.1.25-dev` (1188), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Leftward Home anchor and labeled shortcuts — 2026-11-10

Home halves the selected tile’s left gap from build 1186, with a minimum
inset for the focus outline on compact windows. The shortcut row, logo and
actions use that same left edge. The game logo has at least 72 logical pixels
of separation from the tile’s bottom edge. Broomm settings and Emulator
Settings show their names beside their icons, and the shortcut row scrolls
when space is tight. See the [Home walkthrough](README.md#home-and-save-sync-preview).

Analysis, 774 Flutter tests and one offscreen renderer passed on macOS
27.0.1, with one existing host-gated skip. The tests cover the new anchor
through the ends of the rail, logo spacing, visible labels and controller
access to shortcuts in compact windows. Desktop and compact fixtures were
inspected. Native Windows, Linux and Android interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-home-anchor-left.zip)
is **24,357,153 bytes**, SHA-256
`616e33feb9c781abc59f8ca9eed2d7fb624e363f1dbc5e73b590b101df08d018`.
It is `0.1.25-dev` (1187), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Home shortcut alignment and logo spacing — 2026-11-10

The shortcut row starts at the fixed selected tile’s left edge, above the tile.
Broomm settings and Emulator Settings occupy the first two slots. Update and
Downloads follow when available. Home adds 28 logical pixels above the logo
for at least 48 pixels between the tile’s bottom edge and the logo frame.

Analysis and the 38 affected Flutter cases passed on macOS 27.0.1. The initial
full run passed 773 Flutter cases and the offscreen renderer, with one existing
host-gated skip. Its only failing assertion measured the spacer together with
the Emulator Settings button. Measuring the button itself passed in the focused
run. Desktop and compact previews were inspected. Native Windows, Linux and
Android interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-home-alignment.zip)
is **24,357,669 bytes**, SHA-256
`d306f1bd578c3dfc513c21164fdfd939b460ebf89937be5ab100a179d160e156`.
It is `0.1.25-dev` (1186), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Home logo scale and Store alignment — 2026-11-10

Game Store’s title and Open button share the selected tile’s left edge on Home.
The default logo limits are 780 × 192 logical pixels, one-third smaller than
build 1184. **Broomm settings → Appearance → Logo scale** persists an independent
75–150% multiplier and combines it with UI scale. At 150%, the logo uses the
previous preview’s limits at the same UI scale. Compact layouts still fit
the available width. See the [Home walkthrough](README.md#home-and-save-sync-preview).

Analysis, 774 Flutter tests and one offscreen renderer passed on macOS
27.0.1, with one existing host-gated skip. Regressions cover Store alignment
in desktop and compact windows, preference reload and combined logo/UI scaling.
Native Windows, Linux and Android interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-logo-scale.zip)
is **24,358,700 bytes**, SHA-256
`95f78c6fdb7be99afbb2d681c8e8bd87aa7c09ce625ba86df144fb2dad669178`.
It is `0.1.25-dev` (1185), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Larger Home game logos — 2026-11-10

Home raises the logo’s display limits from 390 × 96 to 1170 × 288 logical
pixels. The logo fits the available width and keeps its aspect ratio.
The logo and the Play/Options row share the selected tile’s left edge at every
UI scale. The artwork fixture checks the displayed dimensions at 75%, 100%
and 150%, plus compact fitting and keyboard access to Play.

Analysis, 774 Flutter tests and one offscreen renderer passed on macOS
27.0.1, with one existing host-gated skip. Desktop and compact renders were
inspected. Native Windows, Linux and Android interaction checks remain pending.

The [universal macOS preview](build/releases/Broomm-macOS-home-large-logo.zip)
is **24,353,856 bytes**, SHA-256
`f65e910f1b2a825b3778c0b9bfbaf92290e404fcf04c1c94ed0e2fb6b3e86f41`.
It is `0.1.25-dev` (1184), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction signatures, all seven
ARM64/x86_64 binaries, setup assets and bridge readbacks passed.

## Home rail position and caption corrections — 2026-11-10

The selected Home tile settles at 27% of the rail viewport from its left edge,
slightly left of one-third across the window. End padding gives both the first
and last tile the same position. Dragging snaps to the nearest tile. Scroll
and growth ease together over 340 ms and honor reduced motion. The caption
uses the viewport width, so it stays readable even for the last tile. Long
titles wrap and move below the rail when they need more space.

The top-left shortcuts use the same control dimensions as the footer Home
button. Game logos use a single logical size limit, allowing the global
UI scale to resize the artwork across the former compact layout breakpoint.
See the [Home walkthrough](README.md#home-and-save-sync-preview).

Analysis, **774 Flutter tests** and **one offscreen renderer** passed on
macOS 27.0.1 with one existing host-gated skip. Regressions cover the first
and last tile positions, long titles on narrow layouts, rapid reversal,
reduced motion, drag snapping, shortcut alignment and logo scaling across
75%, 100% and 150%. Desktop and compact fixtures were inspected offscreen.
Native Windows, Linux and Android interaction checks remain pending.

The [universal macOS archive](build/releases/Broomm-macOS-home-anchor.zip)
is **24,355,690 bytes**, SHA-256
`7c980671dc0a577d24a75447c3344a30236dc760bfba436620d83d412083b4c7`.
It is `0.1.25-dev` (1183), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction deep/strict signatures,
all seven ARM64/x86_64 binaries, setup assets and exact bridge readbacks passed.

## Home refresh and ordinary game saves — 2026-11-10

The shared Flutter Home uses a compact system shortcut row above Game Store
and installed games. The selected tile grows by 38% and shows the platform
badge and game title beside its lower edge, moving the caption below on compact
layouts. Broomm's gradient focus outline is shared by the shell and pairing
controls. The profile footer exposes the offline retry and restores profile
focus on successful reconnection. The persisted 75–150% UI scale changes the
logical viewport for screens, overlays and keyboard while preserving platform
text sizing. Android uses native window insets for immersive system bars,
including a delayed restore after the system keyboard closes. See the
[walkthrough](README.md#home-and-save-sync-preview) and
[Android immersive mode documentation](https://developer.android.com/develop/ui/views/layout/immersive).

Install publication and successful emulator starts update recency under the
existing library metadata lock. Older receipts use their completion date.
The selected ROM retains its identity while reordered, and the additional
timestamp leaves its installation identity intact. Recency is device-local
and shared per server installation.

RomM sync, imports, backups and queued retries transfer ordinary saves.
The save-only store excludes state directories from native capture and restore.
It compares ordinary digests when resuming old pending snapshots and strips
state entries from validated legacy mixed saves. An older state-only head
contributes no ordinary save. Existing local files, old mixed recovery copies
and remote history are retained. Android's full local transactions still
handle supported save states and replay their own journals.

Verification on macOS 27.0.1 / Xcode 27.2, based on `e27cb08` plus this
workspace change, passed analysis, **771 automated Flutter cases** and
**one offscreen renderer**. One existing native-host-gated case was skipped.
The regressions cover selection and controller traversal, compact caption
layout, UI scale persistence and hit testing, offline retry and focus recovery,
receipt ordering and identity, ordinary-save readback, legacy migration,
missing working data and state-only sessions. The Android Kotlin bridge
compiled against the pinned SDK. Android immersive behavior on a device,
physical-controller/owner visual acceptance and Linux/Windows runtime
verification remain pending. Verification used disposable fixtures.

The [universal macOS archive](build/releases/Broomm-macOS-home-refresh.zip)
is **24,337,018 bytes**, SHA-256
`5f8980b37fdbfedf9fa581b39d34b044f6342b34f30c1e8fdc986836a9df8f04`.
It is `0.1.25-dev` (1182), ad-hoc signed and uses normal Application Support
storage. ZIP integrity, source and fresh-extraction deep/strict signatures,
all seven ARM64/x86_64 binaries, setup assets and exact bridge readbacks passed.

## Android confirmed stop and sync

All Android save routes use normal sync after an explicitly confirmed Force
close of a launched game. Broomm records interruption before issuing the
Android package stop and records the sync decision after the stop is
verified. A lost reply, reopened writer or changed save boundary preserves
recovery. Existing interrupted records still require review.

The Thor’s ARMSX2 2.9.2 exit completed native shutdown and then signaled
its own process. Android recorded SIGKILL. Broomm accepts that exit only
for the reviewed package after matching the native shutdown and self-signal
logs to the launched PID and UID and confirming writer absence. Shared
PPSSPP on the reviewed 1.20.4 APK now reuses its native shutdown proof. The
new activity and its shutdown are matched even when Android retains the
same process from an earlier game.

## Android DuckStation shader preferences

The Thor’s private PS1 profile contained native shader-stage sections such as
`[PostProcessing/Stage1]`. The previous settings writer rejected their slash
before the game launched. The settings loan now preserves hierarchical section
names while still validating route keys. A slash in the raw preference key
fails before publication so it cannot be interpreted as part of a section.

## Android session recovery follow-up

The Thor’s build 1176 logs recorded Dolphin’s game activity finishing with
its process still present. Azahar, melonDS and Eden also needed explicit
closure during the owner’s tests. Eden also had a separate native segmentation
fault on its Vulkan worker inside the Thor’s stock Adreno driver. The
standalone return check now reuses a connected root service to match a normal Android process exit to the launched
generation. Cached and interrupted sessions retain recovery. Force close uses
the session’s recorded installation and Android user, checks for surviving
writers and keeps captured progress for local review. The interruption is
recorded before the native effect so a lost reply cannot authorize publication.

Crash Bash’s DuckStation session recovered its progress and later published a
RomM card. Android logged several launches of DuckStation’s emulation activity
from DuckStation’s own process. Broomm’s Return action now raises an existing
game task instead of starting its launcher during a rooted session.

Alone in the Dark failed during the optional Opera option lookup before game
handoff. The Thor’s emulated-storage mount reported a leaf for
`Opera/Opera.opt` while its parent was missing. The root reader now verifies
the parent directories and continues to the next option source on confirmed
absence. Invalid or linked paths remain errors. The Thor passed the native
filesystem fixture and a read-only probe against the exact stale mount entry.

## Android first-run setup follow-up

New shared connections for Azahar, Citra MMJ and PPSSPP prepare their fixed
primary-storage folders through Android's emulated storage mount on rooted
devices. Azahar and shared PPSSPP use `Broomm/Azahar` and `Broomm/PPSSPP`.
The picker starts in the prepared child folder. Existing grants and native
folder choices remain supported. Citra MMJ requires `citra-emu` at the
storage root, initializes its own data and still needs its media permission.
Rooted PPSSPP initializes App Private Data and keeps using its private progress
workflow. If root is
unavailable, the shared picker accepts a folder already configured in the
emulator.

The setup and session dialogs explain Quit or Exit and dismissing the emulator
from Android Recents. Android App info is available for explicit force-stop
after saving and quitting. Root lifecycle proof and writer exclusion still
gate the save transfer. DuckStation's official beta page remains its APK
distribution entry point. The setup dialog explains the browser and Android
installer steps.

## Standalone Android follow-up — ARMSX2

The rooted route checks the reviewed 2.9.2 package, default app storage and
effective card settings. A bounded disc reader identifies the selected PS2
disc from ISO9660 boot metadata, including CHD sectors decoded by the
approved pinned libchdr. The journal swaps only the two default whole
cards and matching native state files, restores standalone originals and
keeps recovery when the writer, disc or installation cannot be verified.
Ordinary cards retain the existing desktop cloud format. State groups bind
the disc identity and exact installed Android APK. See the
[ARMSX2 setup and recovery walkthrough](docs/android-armsx2-root.md).

## Android firmware setup from RomM

The rooted Eden preview uses the active RomM profile to provision missing
Switch keys and firmware during Set up. The standard ARM64 ARMSX2 2.9.2
SDK33 build can likewise provision a missing 4 MiB PS2 BIOS. Both reuse
desktop catalogue selection and checksum validation. The Android bridge
verifies the pinned package and closed emulator before writing, and keeps
existing firmware. ARMSX2’s ordinary Android folder connection remains
separate from its BIOS import. On the Thor, build 1157 imported both
Eden key files and 238 firmware NCAs from RomM and verified the connection.
ARMSX2 imported its BIOS from the same profile. Its native launcher
adopted the BIOS and booted Katamari Damacy to the memory-card prompt.

## Standalone Android follow-up — Eden

The rooted route scopes ordinary saves to the selected Switch title and the
reviewed Eden app’s default NAND. It validates the app-owned media mount,
effective save paths and one initialized console account. The existing Dart
journal retains standalone bytes, isolates RomM profiles and captures only
the selected title’s account and device save directories. Eden must be
closed before file access. Setup can import missing firmware and keys
from RomM. The first packaged launch exposed a read-only Android reply
when clearing a header key and during AES processing of encrypted media.
The code uses owned buffers. Regression tests verify encrypted title
identification and a parse failure. Build 1162 on the Thor restored the
primary profile's existing Super Mario Bros. Wonder save and uploaded,
verified and replayed a new save for the second profile. The Thor used Eden's
app-local Turnip T23 driver after a crash in the stock Vulkan driver.
This verifies ordinary saves. Eden states and Android update/DLC installation
remain outside this increment.
See the [Eden setup and recovery walkthrough](docs/android-eden-root.md).

## Standalone Android follow-up — Citra MMJ

The reviewed standard Citra MMJ APK can verify its primary shared
`citra-emu` storage through root. The check requires the legacy storage
grant, initialized native directories, and process absence. Save transfer
still uses the Android folder grant and the existing journal. Matching
legacy state files are kept in recovery but are excluded from cloud sync
for this build. The Thor granted media and folder access and reached
Mario Kart 7’s title screen from a private filesystem path. A content URI
crashes the standard APK’s legacy launch code. Broomm now stages a
verified private image and records it for removal in session recovery.
Cumulative build 1161 launched Mario Kart 7 on the Thor, uploaded and
verified RomM version 281, replayed the same native save bytes, and removed
the temporary image after exit. The other RomM account retained its original
save and state.
See the [Citra MMJ setup and recovery walkthrough](docs/mmj-shared-saves.md).

## Standalone Android follow-up — Azahar

Setup uses the pinned official Azahar 2126.2 scoped-storage APK for new
installations and keeps an existing configured Vanilla installation. On
rooted Android, Broomm checks the reviewed package, its actual user-data
folder preference, and process absence before using the folder grant. The
existing 3DS save/state transaction still owns staging, readback and recovery.
The explicit shared-folder fallback remains available. Thor build 1146
recovered the primary Mario Kart 7 state after correcting the bridge’s
private snapshot path. RomM readback, byte-exact restore and native state
loads passed for two accounts across builds 1146 and 1148. Both save
histories stayed separate. See the [Azahar walkthrough](docs/android-azahar-folder.md).

## Standalone Android follow-up — Dolphin

The Dolphin increment adds optional root access to the official 2609a
Android release. Setup verifies its default app storage and save settings.
The save transaction identifies the selected disc, scopes GameCube GCI files
by title header or Wii NAND files by title directory, and keeps numbered
states in the exact APK's compatibility group. Process absence is required
for file effects. The shared-folder route remains available. On the Thor,
Luigi’s Mansion synced a game-created GCI and two native states. On build
1152 it restored all three files and loaded the in-game save. Wii Sports
synced its game-created NAND save and two native states, then restored the
exact bytes and loaded the saved sports menu after upgrading to build 1136.
The native startup check also refused a cached Dolphin process with no
recovery record or cloud change. A second RomM account started without the
primary GameCube card or states, then synced and reloaded its own state.
See the [Dolphin walkthrough](docs/android-dolphin-root.md).

## Standalone Android follow-up — melonDS

PR #6 merged as `a3ade0a` after all checks passed. The six remaining Android
standalone apps are melonDS, Dolphin, Azahar, Citra MMJ, ARMSX2 and Eden.

The first follow-up implements rooted Nintendo DS cartridge saves and
matching states for the reviewed melonDS release. Setup checks the package,
Android user, native media generation and effective save preferences. Play
uses the existing journal to preserve standalone files, restore private
progress, capture after process absence and synchronize with RomM. The
ordinary DS save format and existing state identity stay compatible. Setup
checks the pinned official APK hash before Android's installer opens.
Thor build 1132 recovered a real Mario Kart DS cartridge save and 19.5 MB
state from an interrupted session. RomM readback and byte-for-byte native
restore passed, including loading the state in melonDS. A cached melonDS
process on the Thor required Android's app Stop after the native game Exit.
The second saved RomM account created an independent save and state, with
separate cloud versions and cleared recovery journals for both accounts.
See the [melonDS walkthrough and evidence](docs/android-melonds-root.md).

## Rooted DuckStation transactions — Thor validation

PR #6 now implements Dart-owned private whole cards, publication/build-specific
states, private preference loans, RomM BIOS provisioning, journals, recovery and
full private backups for the reviewed beta's ARM64/user-0 boundary. Setup,
Open emulator, Play and Remove use the compact existing actions. Native file
effects require process absence. A small owned NDK/JNI mechanism freezes a
verified idle cache and rechecks native writers plus a completed framework
client pause before generation-bound disposal. No external runtime dependency
or upstream APK redistribution is added.

Four-ABI compilation, real Thor disposable kernel/file regressions, an actual
paused-menu disposal, real binary pause evidence and native Slot 4 envelope
validation pass. Original native settings, BIOS and Slots 1–4 remain identical.
Host checks cover two-account cloud transactions, preferences, unsafe/lost-reply
recovery and serialized automatic completion. On Thor build 1126, Mega Man X4
loaded the owner's existing card, created a second card in-game, and loaded
that save after automatic Close Game sync and RomM readback. Native states
replayed under fresh document grants. Both profiles kept their states and
preferences separate; offline progress uploaded after reconnecting. Restarting
Broomm while DuckStation was running kept the journal and refused capture
until normal Close Game. Recovery then published and read back the progress
and restored the standalone settings. Remove backed up both profiles before
Android uninstalled DuckStation; setup after reinstall restored both profiles
under the new installation, and their progress synced again. Preservation
audits passed for existing PSP and RetroArch progress. All CI checks and five
packages passed for the installed source.

The Sega 32X follow-up verified Chaotix gameplay, independent PicoDrive states
for two accounts, automatic upload and readback, and replay of the owner's
state with exact SRAM restoration. New in-game cartridge progress was not
written during the test, so its in-game save and load remain unverified.
No other standalone emulator enters PR #6.
See the [implementation and evidence boundaries](docs/android-duckstation-transactions.md).

## DuckStation read-only storage increment — 2026-11-08

PSP PR #5 merged as `d30d5dd` after its final CI and Thor acceptance. The next
standalone branch adds initialized DuckStation app-files metadata to the global
root inspector. Exact user-0 paths, mount correspondence, owner/group/label,
permissions, regular settings-file identity and stable observations are verified
without reading settings contents or creating a save connection. The dialog
distinguishes this app-files snapshot from selected save-folder inspection.
Eleven focused Flutter cases, Kotlin/JVM refusal boundaries, bridge compilation
and targeted analysis pass. Direct production-script/parser execution on the
Thor preserved native settings bytes/metadata. Official beta 12126 initialized
through native UI and detected Odin Controller; the later game/BIOS/handoff
evidence is recorded below. Production writer and account-save integration remain pending. See [evidence and next requirements](docs/android-duckstation-root.md).

Build 1118 subsequently passed the complete in-app diagnostic, unchanged native
settings/BIOS, both saved-account restorations and repeated PSP/RetroArch
preservation audits. All CI checks/five packages passed for `7fc0e8f`.
Native PS1 research found a fresh-boot defect hidden by successful state resume:
the reviewed beta consumes a translated document path, not a raw content URI.
The next correction adds read-only document aliases and version/signer-bound
launch translation; JVM refusals and bridge compilation pass. Actual Broomm
provider test on build 1119 exposed that document-shaped aliases on a generic
content provider are insufficient. An opaque-ID experiment also misresolved
the optional SBI sidecar to the ROM. A dedicated read-only DocumentsProvider
now keeps related-file identity correct, with no browsable roots or write
capability. Build 1120 passed real provider fresh boot, native Slot 2 creation,
normal Close Game and complete grant revocation. Its replay under a new grant
warned about the expired embedded CD path, so reliable states are not accepted.
A Dart-owned stable content-set identity now addresses that native reference
without retaining access between sessions. Build 1121 passed the corrected
native Slot 3 replay after complete permission
revocation, a Broomm restart and a fresh grant. The regular preview was restored;
both saved accounts and all earlier PSP/RetroArch inventories passed again.
Its content hashing took about 4.9 seconds per 380-MB launch and contradicted
the product's no-launch-ROM-scan rule. The current correction derives the stable
identity from the installed RomM publication record and metadata instead.
Forty-two focused tests, all 750 source tests (one existing host skip) and
analysis pass. All CI checks/five packages passed as `fef7564`; build 1122
replayed a newly saved Slot 4 after complete revocation, Broomm restart and
regrant without the expired-media warning. Receipt/metadata preparation took
4 and 3 ms on the Thor. Original settings and all four native slots are verified;
normal-preview restoration and the repeated preservation audit are recorded in
[the scoped device evidence](docs/android-duckstation-thor-handoff.json).
Native Slots 1–4/resume remain unassigned; ordinary-save/input/root-session
acceptance is still outstanding. Native logging research also shows why a
cached process or system-destroyed callback alone cannot prove asynchronous
state publication has finished.

## Rooted PPSSPP sessions — Thor and packaged acceptance passed

PR #5 implements Android 11+/user-0 root saves for the reviewed regular PPSSPP
1.20.4 universal APK. Dart owns account-private memory sticks, console identity,
settings loans, game/state synchronization, full private backups and recovery.
Native adapters provide bounded file effects and positive normal-shutdown proof;
cached Java processes alone do not establish either a live or closed writer.
Gold, other APKs and other storage selections retain the shared-folder route.
No additional runtime dependency was added.

Full CI build **1114** (`eb3d505`) passed the Thor acceptance: content-URI launch,
LocoRoco player-state replay, separate Lumines II ordinary saves for both saved
accounts, first-account reload after switching accounts, live-writer refusal,
separate Android tasks, in-app Return preserving Broomm, automatic normal-Exit
synchronization and the **Open PPSSPP → Exit → Check and play** recovery flow.
With Wi-Fi disabled and no default network, ordinary loading and a new manual
state worked. Normal Exit retained pending progress; restoring Wi-Fi automatically
published primary 260, and a fresh native session loaded that state.

Normal **Remove** verified both complete private backups, uninstalled PPSSPP,
cleared setup and retired both profile records. Normal **Set up/Play** restored
each account into a new nonce/storage generation while preserving its console
MAC, ordinary files, states, controls and global undo. Both native ordinary saves
loaded after reinstall; every parsed preference matched its pre-uninstall copy.
The test separately restored all seventeen original standalone files from a
verified archive using the new native UID/labels. This test preservation does not
change Remove's documented deletion of external standalone data. Final journals
are absent, selection is restored and all checkpoints are acknowledged.

The repeated audit preserves all 49 earlier RetroArch progress files, nineteen
managed native files, thirteen original files, four retained VMU backups, fifteen
cores and eighteen platform bindings. DuckStation begins separately with the
read-only increment above.
The [device evidence](docs/android-ppsspp-thor-acceptance.json) separates injected
ADB input from owner actuation and native profile saves from scored gameplay.

The last fresh install exposed a raw missing-directory xattr error before native
initialization. The correction gives **Open PPSSPP / App Private Data / Exit**
guidance only for ENOENT. Three real Android fixture cases pass: missing storage,
existing label and distinct ENOTDIR failure; bridge compilation also passes.
All 36 focused Flutter workflow/UI cases passed for the handoff correction;
its complete Windows/macOS/Linux checks and five CI packages passed. The final
message correction passes all CI checks/five packages as `62a3643`. Build 1115
is installed on the Thor and passed saved-sign-in restoration, guarded launch,
normal Exit, automatic sync and unchanged checkpoints. The current universal
macOS ZIP passed archive and source/extracted deep-strict signature verification.
The pinned native app's first run required a second normal open/Exit after its
own settings-save failure; unknown shutdown still refuses safely.

After Android discarded an older shutdown log, build 1115 safely refused Play.
**Open PPSSPP → Exit → Check and play** recovered normally. Its explicit native
menu open changed only original `General/RunCount` (8 → 9); all other original
preferences and file bytes/ownership remained unchanged. Native `.nomedia` and
`controls.ini` timestamps refreshed during that menu visit. This conservative recovery remains
required whenever cached-process closure evidence is unavailable.

See [the walkthrough and boundaries](docs/android-standalone-root.md).

## Standalone Android root discovery — 2026-11-08

PR #4 merged as `eb6fc60` after the current normal CI package passed the Thor
save/state/account/offline and preservation checks. The next branch begins
PPSSPP with read-only native memory-stick discovery in the existing root
inspector. It distinguishes selected app-private external storage from other
locations, verifies mount correspondence and ownership, and keeps failed
observations visible. Both direct production-script execution and build 1107's
in-app diagnostic passed on the Thor, preserving selection/configuration hashes.
The official PPSSPP 1.20.4 APK booted a verified LocoRoco CSO and replayed an
unassigned native state; touch/Back and normal Exit worked. All six retained
state/thumbnail files were unchanged; ordinary SAVEDATA remained empty. No PSP
Broomm session/cloud publication occurred. Native Exit leaves the Java process
cached, and global load undo also needs profile isolation before save writes.
The full suite has 727 passes and one existing host skip; analysis, Kotlin/JVM
checks and all five CI packages pass. Build 1107 also preserved all accepted
RetroArch progress, native files, fifteen cores and eighteen connections.
PPSSPP root save writing, ordinary-save/account round trips and other standalone
apps remain pending; see
[implementation, evidence and next constraints](docs/android-standalone-root.md).

## Flycast Thor acceptance — 2026-11-08

The corrected `3d69684` direct-AOT preview passed the native Dreamcast round trip:
retained File 1 loaded before a separate Chaos gameplay-state load; VGA survived
fresh native processes. Missing legacy-name recovery completed through Broomm,
then primary 252 held native `MK-51000` cards and the original matched state.
Normal fresh Play/Quit synchronized automatically without duplicate primary.
Account 3 started with empty working/original files and no inherited VGA,
created its own distinct VMU/File-2 state and published separate primary 253.
Account 2's return restored all five exact progress files. Its preparation and
native boot also passed with Wi-Fi disabled/no default network, followed by
restored Wi-Fi, independent state load and normal final sync.

The preservation audit verifies all 49 earlier progress files, 19 managed native
files, 13 original files, fifteen cores and eighteen bindings; both journals are
absent. All four retained first-failed-test native card backups remain intact.
The 318-line final scoped log contains one expected offline-connectivity warning.
All 726 source tests pass with one existing host skip, alongside clean analysis.
That preview retains manifest 1098 and 157 unchanged non-Dart payloads; it is
distinct from a full Gradle package. Current CI build 1104 now passes normal
saved-sign-in restoration, exact five-file/VGA restoration, Chaos state load,
automatic normal-Quit sync and the repeated preservation audit. Multi-file
media remains a format follow-up. Account 3 also fresh-restored all five
published files, loaded its own File-2 state and quit normally without changing
primary 253. See
[exact device evidence](docs/android-retroarch-flycast.json).

## CI bootstrap correction — 2026-11-08

Hosted Devbox preparation now passes on every applicable runner; all platform
checks, macOS native tests, four desktop packages and four independent Mesen
ABIs passed. Android reached its unchanged Gradle wrapper and separately hit
another GitHub browser-asset HTTP 504. A second concrete seed now verifies the
same official Gradle 9.3.1 complete ZIP in the private wrapper cache through its
release API, preserving the wrapper/version/URL. Three additional regressions
include a separate Java process holding the actual Flutter-supplied wrapper's record
lock. All six bootstrap cases pass. Corrected hosted run 42473079266 passes every
check and all five target packages, and independent Mesen run 42473079283 passes
all four ABIs. The initial missing-generated-wrapper regression failure is
retained; tests now resolve the pinned Flutter SDK wrapper after preparation.

Repeated clean-runner Devbox binary-download failures blocked current Android
packaging before compilation. The existing 0.18.4 tool/action pins now have an
explicit official release-asset API cache seed with archive/binary hashes,
bounded reads, credential-free storage redirects, exclusive publication and
foreign-cache preservation. The action still owns Nix/version setup. Three
bootstrap regression cases and workflow lint pass locally; all four actual
official archives pass the production verifier without executing foreign-host
binaries. Subsequent hosted results are recorded above. See the
[commands, provenance and effects](docs/ci-devbox-bootstrap.md).

## Flycast native VMU naming — 2026-11-08

The direct `c0b7c0a` Thor preview restored primary 251, opened Sonic Adventure's
existing File 1 through its own VMU menu, and separately loaded the Chaos fight
state. VGA was changed in the native menu and written to the session options.
Normal Quit then correctly stopped at missing working paths: the actual core
had read all four legacy `Sonic Adventure.*.bin` cards, full-saved them as
`MK-51000.*.bin` and removed the old names. Every card and the state remained
byte-identical. No new shared system cards were created. This is still not an
accepted automatic Dreamcast round trip.

The correction holds all new game/resource bytes before validating Flycast
working data. Only a missing legacy content-name VMU with one new same-port
destination, one common native game ID and no competing/previously installed
destination is accepted inside the already verified private profile/game
boundary. Missing established game-ID cards, missing states and ambiguity still
retain recovery and refuse publication. Other cores keep their original
missing-path check. Three workflow regressions cover changed four-port saves,
original-card restoration, fresh replay and the refusal boundaries. All 97
focused cases and clean analysis pass. The full suite has 726 passes, one
existing host skip and no failures, with 358 unchanged source fingerprints.
Installed recovery acceptance is pending; the failed Thor journal remains
intact for that check.

## Flycast offline boot choice — 2026-11-08

Confirmed-empty firmware discovery now retains an explicit HLE choice in the
profile/platform firmware record. Later Play reuses it without requiring RomM
connectivity. Missing records, failed/cancelled discovery, another platform and
conflicting known-ROM records cannot become confirmed absence. Existing BIOS
objects and console/save identity remain unchanged. Focused cache/recovery
checks pass. The complete suite has 723 passes, one existing host skip and no
failures, with 358 unchanged source fingerprints and clean analysis. Packaged
offline acceptance remains pending.

The `c0b7c0a` Android CI package is blocked before compilation: the original
Gradle distribution request returned HTTP 504, and two bounded reruns failed
the pinned Devbox bootstrap download (curl 22). Other platform jobs and the
independent four-ABI Mesen workflow passed. Original failure logs are retained.
For continued Thor testing, pinned Flutter directly compiled all three current
Dart AOT libraries. A local preview keeps the verified build-1098 manifest and
all 157 other APK payloads byte-identical, with verified alignment/signatures
and an in-place stable-key upgrade. It is not a successful current Gradle/CI
package. Its live session restored primary 251's four VMUs and matched state,
and the actual `reicast_` All VMUs/disabled-linked settings with no new system
VMUs. Game-native load, preference retention and two-account acceptance are
still being checked. The first failed test's four native cards and private
capture were retained; a scoped manual recovery followed by Broomm's normal
recovery and explicit device-progress review published primary 251. This is
diagnostic recovery, not an automatic card-conversion feature.

## Flycast Android option-prefix correction — 2026-11-08

Build 1098 boots Sonic Adventure with HLE and reaches real controller-driven
gameplay. A manual 9,698,587-byte state was created. The first normal Quit
correctly refused synchronization and retained that state plus four system VMUs,
console flash and core options. The cause is Broomm supplying only `flycast_`
settings while the actual official Android core consumes `reicast_` settings.
This is not accepted Dreamcast save synchronization.

The correction reads/preserves both concrete option prefixes and supplies the
required all-port/private VMU settings for both. Return checks still refuse
system VMUs and changed storage modes. The pinned source's
`libretro_core_option_defines.h`, all four real library payloads and a retained
non-sensitive native options fixture independently establish the Android prefix.
All 108 focused tests pass; the complete suite has 720 passes, one existing host
skip and no failures, with clean analysis and unchanged source fingerprints.
Packaged correction, save restoration, preference retention and two-account
Dreamcast acceptance remain pending. The failed first test remains recoverable;
there is no automatic fallback-card conversion feature.

## Optional Flycast boot ROM correction — 2026-11-08

Packaged build 1097 completed normal Dreamcast Setup, verified Flycast's hash,
and retained fourteen earlier cores and seventeen existing connections. Sonic
Adventure (RomM 6981/platform 27) downloaded as a 915,557,486-byte CHD. Play then
incorrectly required a retail boot ROM before any emulator session began.

The pinned Flycast source uses built-in Reios HLE when no boot ROM is present.
Source now permits that native fallback only after successful, confirmed-empty
firmware discovery with no known cached image. Invalid/ambiguous candidates,
catalogue failures and missing/damaged known firmware still block Play. A new
explicit boot marker separates HLE sessions from incomplete older BIOS records;
console flash, VMUs, options, capture and cleanup retain their checks. All 88
focused firmware/root-save cases pass, including HLE round trips and console
reuse, legacy damaged-record refusal and discovery failure boundaries. Analysis
is clean; the full suite has 717 passes, one existing host skip and no failures.
Packaging and installed correction acceptance remain pending.

## Rooted Flycast source increment — 2026-11-08

Dreamcast Setup pins source `7adbf3c` at retained artifact commit `f51373b`.
Version 16 settings preserve versions 1–15 and all seventeen earlier bindings.
The initial concrete route accepts self-contained, parent-free CHD v5 images up
to 2 GiB physical/logical size. Canonical 2 MiB `dc_boot.bin` comes from this
platform's RomM firmware catalogue, with immutable cache repair retaining old
objects. CUE/GDI/M3U/CDI transport and Naomi/Atomiswave are not enabled here.

Native game-ID VMUs and legacy filename VMUs retain desktop-compatible names
and exact 128 KiB lengths in private profile/game folders. Eight native plus
eight legacy cards are bounded separately from matched states; only Flycast
gets a 64 MiB state / 128 MiB total progress limit. Session options force All
VMUs and disable linked DreamPotato storage, while preserving other native and
per-game preferences. Normal close captures those editable values separately
from cloud progress. Remove clears only owned configuration after verified
uninstall, retaining progress, console objects and recovery across profiles.

Mutable `dc_nvmem.bin` is a local profile console identity shared across that
profile's games, never one game's cloud VMU or immutable BIOS. Version-5 resource
records retain initial identity, native resources, private captures, publication
readbacks and recovery without source firmware/cache or the general marker.
Missing known flash is damaged recovery. New game progress is held privately
before auxiliary checks. Mid-session VMU-mode/linked-storage changes retain
ordinary saves/states plus fallback VMUs for manual recovery and block sync;
no implicit card selection, conversion or deletion resolves that ambiguity.

Native selectors and resource operations bind core, package/user, profile/game,
configuration nonce, UID/label, closure and exact metadata. A new native test
reproduced cleanup of an interrupted install rejecting its own retained hard
link. Recovery now verifies precisely the expected two names/inode/checksum
before unlinking the incoming stage, with strict extra-link/writer refusal.
The correction also covers the existing Lynx/Opera/Saturn resource boundaries.
The original failing log and AndroidRuntime stack remain recorded locally.

All 107 focused cases, four actual ABI downloads and 26 disposable Thor native
groups pass. The exact 64 MiB state boundary and oversized refusal pass; the
exact 2 GiB image staged in 4,496 ms under the unchanged 30-second deadline.
Bridge/fixture compilation and clean analysis pass. The final full suite has
714 passes and one existing host skip, with 357 source/test input fingerprints
unchanged throughout the run. Packaged Flycast BIOS,
gameplay, in-game saves, states, preference retention and two-account acceptance
remain pending. Multi-file media remains unfinished; PR #4 stays draft.

## Installed native writer guard — 2026-11-08

Build 1096 (`a01bfd6`) upgraded in place with the retained preview key and stable
UID. The original saved sign-in opened without a password. Tetris Play restored
its existing state hash, reached the title/attract sequence, and normal Quit
triggered automatic capture/restore/sync without a closure confirmation. Primary
223 and its state stayed unchanged. All 49 accepted progress files, 19 managed
native files, 13 original standalone/managed files, fourteen cores and seventeen
bindings remain intact; journals were cleared. Its thirteen scoped log lines
contain no warnings/errors. A copied Saturn line-count threshold was inapplicable
to this short session; actual launch identification, verified exit and checkpoint
readback establish completion. Application CI `42455382622` passed all checks
and five packages; Mesen `42455382608` passed all four jobs/post-job steps.
This predates the later interrupted-resource correction and Flycast. See the
[device evidence](docs/android-root-writer-guard.json).

## Native rooted progress writer guard — 2026-11-08

Review found ordinary root save replacement and ROM cleanup relying on Dart's
previous process observation. The service now verifies the selected package is
idle before and after progress operations, and native publication/removal checks
again at its mutation boundary. A writer appearing during staging leaves the
old public save and private retry stage intact. Active/unknown writers also block
idempotent replay, ROM publication and pending/published ROM cleanup. Inspection
and lifecycle observation remain read-only and usable while the emulator runs.

Bridge and fixture compilation pass. All 21 disposable Thor native groups pass,
including two new groups with explicit held/arriving writer gates and closed
retry. The exact 1 GiB image fixture completed in 2,769 ms under its unchanged
30-second deadline. This is mechanism verification; an installed APK using the
new service guard and its operation timings still need packaged acceptance.
The earlier Saturn build 1093 acceptance predates this correction. No game,
account or existing native progress was modified by these disposable fixtures.

## Flycast artifact preparation — 2026-11-08

Four unmodified official Libretro ABI archives identify native source `7adbf3c`.
Source/archive/library hashes, ELF identities, Android-only system dependencies,
original CMake inputs, GPL-2.0-or-later and component notices are retained under
`vendor/android/flycast/7adbf3c`. Exact gitlinks and conservative source/notices
for eleven potential components and two nested sources are recorded. Optional
linkage and exact upstream Android NDK reproduction are not asserted. No BIOS
or game is bundled. Archive and payload hashes/ABI identities pass local readback.
This artifact increment enables no route; concrete VMU, mutable console flash,
media, state/recovery and packaged Thor acceptance remain separate work.

## Rooted Beetle Saturn device acceptance — 2026-11-08

Build 1093 (`277113b`) passed normal Saturn Setup and The Legend of Oasis
(RomM display title The Story of Thor 2) Play on the Thor. Both regional BIOS
files matched their canonical MD5 and transfer SHA-256 in the actual native
session. System 0 and Cartridge 0 saves, 32 KiB SRAM, 512 KiB cartridge,
12-byte console settings and a 1,848,374-byte manual state published as primary
247. Fresh Play restored every hash. The game's own Continue loaded System 0
and, in a separate fresh process, Cartridge 0 before any Load State. Manual
Load State independently resumed the Aquaria save-circle scene.

An attempted soft-reset entered Save mode instead and saved the test cartridge
again; that copy was retained as primary 248. It is not counted as a load test.
The subsequent verified cartridge load and manual-state restore published 249.
Account 3 began empty, with Continue disabled, and published different initialized
memory and an opening-dialogue state as primary 250. Returning to account 2
restored all four primary-249 hashes and its gameplay scene. Final normal Quit
retained 249. All 41 earlier progress files, 19 managed native files, 13 original
standalone/managed files, fourteen core hashes and seventeen bindings remain
intact. Both saved sign-ins opened without passwords; no active journals remained,
and 163 scoped log lines contained no warnings/errors.

Application run `42449620564` passed all checks and five packages; independent
Mesen run `42449620562` passed all four native jobs and post-job steps. The
current universal macOS archive passes input fingerprints, ZIP integrity and
source/extracted deep strict signatures. The separate local full-suite Astris
capture failure below remains unresolved. See the [device evidence](docs/android-retroarch-saturn.json).
Other ABI gameplay, special cartridges, selected Mednafen/shared/4 MiB modes,
CUE file sets and completed-game progression are not newly established. Flycast
and multi-file transport remain unfinished; PR #4 stays draft.

## Rooted Beetle Saturn source increment — 2026-11-08

Independent Saturn Setup pins v1.32.1 `30f4c12` at artifact commit `88b71d1`.
Version 15 settings retain versions 1–14 and earlier platform connections.
Concrete preparation accepts a self-contained CHD v5 up to 1 GiB, verifies both
regional BIOS images from RomM and retains immutable profile cache objects.
Explicitly selected KOF95/Ultraman ROM cartridges have separate canonical
verification. Multi-file CUE transport and automatic special-cartridge detection
are not implemented. Core, ABI, configuration and actual native option precedence
are checked again after preparation, before cloud inspection/native effects.

The default Libretro `.srm` contract matches existing desktop Saturn progress.
Selected Mednafen `.bkr`, shared names, 12-byte `.smpc`, 512 KiB `.bcr` and 4 MiB
`.4mb.bcr` remain native filenames. Existing progress whose internal-memory or
cartridge layout disagrees with the selected mode blocks Play without conversion
or deletion. Version-4 swap records bind BIOS, disc and configuration transactions;
resources stay separate from progress. Recovery works without the general marker,
firmware cache or staged native resources. Earlier version-1/2/3 recovery remains.

Clean analysis, bridge compilation, all 91 focused cases, four actual ABI download
checks and nineteen disposable native fault groups pass. The full macOS suite
records 697 passing tests, one existing host skip and one unrelated Astris native
application-capture failure; that three-case suite subsequently passes in isolation.
The full run is not claimed green, and no timeout/assertion was relaxed. Packaged
Saturn gameplay, BIOS/save/state restoration and two-account acceptance remain
pending. Flycast and multi-file transport remain unfinished; PR #4 stays draft.

## Beetle Saturn artifact preparation — 2026-11-08

Four unmodified Android ABI archives identify **v1.32.1 `30f4c12`**; the older
core-info display version is stale. Source/archive/library hashes, ELF ABIs,
Android-only libc/libm/libdl dependencies, original Android recipes, GPL-2.0
and 168 embedded component-notice blocks are retained under
`vendor/android/mednafen_saturn/1.32.1-30f4c12`. Exact upstream NDK reproduction
is not claimed, and no retail BIOS/game is bundled. This artifact increment
enables no route. Concrete BIOS/disc handling, native backup-memory companions,
state/recovery and packaged Thor acceptance remain pending.

## Rooted Opera device acceptance — 2026-11-08

Build 1090 (`09ccf43`) passed normal 3DO Setup and Alone in the Dark Play on the
Thor using the core's embedded boot ROM. Emily's in-game Save Game 1, 32 KiB
NVRAM and 1,274,682-byte manual state published as primary 245. Fresh Play
restored both files byte-for-byte; the game's own Load a Saved Game loaded the
attic save before any state load. Manual Load State independently resumed the
recorded scene. Account 3 began with an empty working inventory and published
different initialized NVRAM and an introduction state as primary 246. Returning
to account 2 restored its original files and scene; final Quit retained 245.

All 37 earlier progress files, 19 managed native files, 13 original standalone/
managed files, thirteen core hashes and sixteen bindings remain intact. Both
saved sign-ins opened without passwords, journals/session files were cleaned,
and all 145 scoped operational log lines have no warnings/errors. Application
run `42434249241` passed all checks and five packages; independent Mesen run
`42434249252` passed all four native jobs. The current macOS archive passes ZIP,
input-fingerprint and source/extracted strict signatures for both architectures.

ADB's virtual keyboard occupied native port 1 on one relaunch. Selecting the
Thor controller in that unsaved test configuration restored input; subsequent
hardware-event launches assigned it to port 1 normally. No runtime/input default
or saved standalone configuration was changed. See the [exact device evidence](docs/android-retroarch-opera.json).
Selected external BIOS/font use, other ABI gameplay, cross-device gameplay and
completed-game progression are not claimed. Flycast, Beetle Saturn and multi-file
disc transport remain pending; PR #4 stays draft.

## Rooted Opera source increment — 2026-11-07

Independent 3DO Setup pins Opera 1.0.0 `370d9a2` at retained artifact commit
`7d8f0c9`, also held by `android-opera-1.0.0-370d9a2`. Version 14 settings retain
versions 1–13 and every earlier connection. Normal locked preparation verifies
one self-contained CHD v5, ISO or BIN image, with a concrete 1 GiB physical/logical
limit. CHDs with parents, incomplete headers and BIN/CUE sets are refused visibly;
multi-file CUE transport remains unfinished. A cancellable read-only worker binds
the inspected CHD header to the exact hashed bytes. Native handoff keeps that
digest, streams the image and preserves earlier cores' limits/path restrictions.
After lengthy preparation, core/configuration/options are checked again before
cloud inspection or native writes; an external edit requires a fresh Play.

The pinned core uses its built-in open-source boot ROM by default. Selected
external BIOS/font images require canonical size/MD5 and verified transfer from
this platform in RomM; immutable profile cache objects survive repair. Native
resource operations bind core, profile/game, configuration nonce, filename,
size/hash, ownership, label and verified closure. Version-3 receipts retain these
resources separately from progress and preserve old version-1/2 recovery. Lost
replies recover without cache, staged BIOS or general marker; mismatched cores,
transactions and foreign firmware records retain recovery.

Native 32 KiB NVRAM retains per-game/shared modes, every version 0–9 and the
desktop ZIP/raw-save contract. Truncated NVRAM is damaged recovery. Read-only
inspection follows game/folder/core/global option precedence and refuses
conflicting or included option files. Shared mode remains private to this
profile/game. Rooted session configuration now resolves empty/relative option
paths against RetroArch's original configuration, preserving native preferences
when the session configuration lives elsewhere.

All 688 Flutter tests (one existing native-host skip), 96 focused cases, clean analysis, four real
ABI download checks and seventeen disposable native groups pass. The exact 1 GiB
image fixture staged in 3,349 ms under the unchanged 30-second native deadline.
An existing cartridge-disc rejection caught a path scope regression; the Opera
scope correction preserves that assertion. Initial fixture reuse/type/import/
test-path diagnostics are retained. Packaged Opera BIOS/game/NVRAM/state checks
remain pending. Flycast and Beetle Saturn still need concrete integration, and
the requested complete milestone remains draft.

## Opera artifact preparation — 2026-11-07

Four unmodified Android ABI archives identify Opera 1.0.0 source `370d9a2`.
Source/archive/library hashes, ELF identities, Android-only dependencies,
original recipes and 97 embedded component notices are retained. The modified
LGPL/non-commercial FreeDO terms and embedded Opera Boot GPL-2.0-only license
remain explicit. All four libraries contain the pinned source's exact compressed
128 KiB open-source boot ROM; its uncompressed hash and separately referenced
upstream source archive are recorded. No retail BIOS or game is bundled. Exact
Android NDK or source-to-boot reproduction is not claimed.

Unlike older core metadata, this pinned source defaults to its embedded boot
ROM. User-selected external BIOS/font resources still require concrete verified
preparation. Native NVRAM mode/version, multi-file disc staging and packaged
acceptance remain unimplemented; this artifact-only increment enables no route.

## Rooted FinalBurn Neo device acceptance — 2026-11-07

Build 1087 (`36c9e8d`) passed normal Arcade Setup and The Simpsons Play on the
Thor. The complete `simpsons2p.zip` reached FBNeo intact, passed its native ROM
check and reached stage-one Marge gameplay with movement/action input. Normal
Quit captured nested 128-byte NVRAM and a 5,654-byte gameplay state as primary
243; fresh Play restored both byte-for-byte and Load State resumed that scene.
Account 3 started with an empty working inventory and published a distinct
3,745-byte character-selection state as primary 244. Returning to account 2
restored its original files/scene; final Quit retained primary 243. Default
NVRAM bytes match between accounts; distinct state bytes establish separation.

All 33 earlier progress files, 19 managed native files and 13 original
standalone/managed files remain unchanged. Twelve core hashes, fifteen bindings,
both saved sign-ins and journal/session-file cleanup pass. All 85 scoped log
lines are free of warnings/errors. Application run `42430012291` passed every
check and all five packages; independent Mesen run `42430012217` passed all four
native jobs. The current macOS archive passes input fingerprints, ZIP integrity
and source/extracted deep strict all-architecture signatures. See the
[device evidence](docs/android-retroarch-fbneo.json). Other ABI gameplay,
cross-device gameplay, completed stages and special arcade peripherals are not
claimed. Three selected cores remain pending; PR #4 stays draft.

## Rooted FinalBurn Neo archive/save source increment — 2026-11-07

Independent Arcade Setup pins the retained four-ABI FBNeo build at `299e4ce`,
also held by `android-fbneo-1.0.0.03-20261107`. Version 13 settings preserve
versions 1–12 and every earlier connection. Complete ZIP ROMsets keep their
original set/chip names and reach the core intact; Broomm checks safe ZIP
structure and bounds without extracting chips. The concrete route accepts
128 MiB archives, 512 MiB expanded totals and 128 MiB entries. Earlier cores'
limits remain unchanged. Rooted 7z, automatic parent/BIOS/CHD acquisition and
special arcade peripherals remain outside this increment.

Driver-named `.fs/.nv/.hi/.memcard` and the game-private `shared.memcard` retain
the desktop nested ZIP save contract, with APK/ABI/core-matched states. Native
selectors reject foreign drivers, temporary/nested paths and another core's
requests. Recovery retains the original state group even without the general
marker; it no longer infers a state's filename from an ordinary-save prefix.
The native handoff uses the exact hash validated around ZIP inspection; a
controlled source replacement retains recovery instead of staging new bytes.
Missing working NVRAM remains damaged recovery. Setup persistence and generic
connection reporting cover the new route and retain earlier routes.

Clean analysis, all 676 Flutter tests (one existing native-host skip), 81 focused
checks and fifteen disposable Thor filesystem/launch groups pass. The bridge
and fixture compile. An initial migration regression caught an omitted persisted
Arcade binding; corrected checks pass. The first native fixture targeted a
new-publication checkpoint on an existing replacement; runtime diagnostics
identified that test error, and the corrected setup passes without relaxing its
assertions. All original failure logs remain retained. Packaged FBNeo gameplay/
NVRAM/state acceptance remains pending. Three other selected cores still need
their concrete integration; PR #4 stays draft.

## FinalBurn Neo artifact preparation — 2026-11-07

Four unmodified Android archives are retained with per-ABI source provenance:
ARM64/x86 embed `d15071a`; ARMv7/x64 embed `4cdb31f`. The corresponding inspected
Libretro wrappers are identical, including native NVRAM/memory-card paths;
driver differences and state-build identities remain distinct. Source/archive/
library hashes, ELF identities, Android recipes, complete upstream non-commercial
FBNeo/MAME terms and component notices are retained. All four libraries depend
only on Android libc/libm/libdl. No NDK reproduction or gameplay is claimed.
This artifact-only increment enables no new route; concrete archive/nested-save
handling and packaged acceptance remain pending.

## Rooted Lynx device acceptance — 2026-11-07

Build 1083 (`03dec28`) passed normal Lynx Setup and Crystal Mines II Play on
the Thor. RomM supplied the canonical 512-byte BIOS; both native session copies
matched its MD5/SHA-256, and the second launch reused the same verified cache
object. Level-one movement/action and manual Save/Load State passed. The
34,966-byte gameplay state restored byte-for-byte; final normal Quit synchronized
unchanged primary 242. No ordinary SRAM was synthesized. A disconnected-network
Lynx session, completed level and other ABI gameplay are not claimed.

All 24 earlier additional-core progress files, eight GBA/SNES files, 19 managed
native files and 13 original standalone/managed files remained unchanged. Eleven
core hashes, fourteen bindings, both accounts' distinct earlier histories,
journal removal and temporary BIOS cleanup pass. All 36 scoped log lines are
free of warnings/errors. Application run `42427026470` passed every check and all
five packages. The current macOS archive passes input fingerprints, ZIP integrity
and source/extracted deep strict all-architecture signatures. See the
[device evidence](docs/android-retroarch-lynx.json). Four selected cores remain
pending; PR #4 stays draft.

## Rooted Lynx firmware/state source increment — 2026-11-07

Independent Lynx Setup now pins the retained four-ABI Beetle Lynx artifacts at
`a62e24f`, also held by `android-lynx-1.24.0-fcdefcf`. Settings version 12 reads
versions 1–11 and preserves every earlier connection. Raw/safe-ZIP
`.lnx/.lyx/.bll/.o` cartridges and build-matched states use the existing Dart
supervisor; no ordinary SRAM is synthesized for this state-only core.

Normal locked Play obtains the uniquely identified, canonical 512-byte
`lynxboot.img` from the active platform in RomM. Transfer/catalogue MD5 and actual
canonical bytes are verified; immutable profile-owned cache objects allow
verified offline reuse. Old/damaged objects are retained during repair, while
unreadable/conflicting metadata remains an error. Preparation is cancellable;
its session lease remains held until acknowledgement, and an uncertain writer
retains both staging and the lease until restart.

The concrete native BIOS descriptor operation requires the exact core,
profile/game/configuration nonce, size, hash, UID/label and verified closure.
Version-2 Lynx swap receipts retain resource ownership before publication;
version-1 transactions remain readable. Recovery works without the cache or
staged BIOS and after loss of the general marker, preserving the state group.
Edited resources and lost replies retain captured progress and retry safely.
Firmware never enters save inventories or cloud bundles. Earlier resource
limits and native save/config allowlists are unchanged; the common private
copy now stops immediately if its source exceeds the recorded size.

Clean analysis, all 670 Flutter tests (one existing native-host skip), 75 focused
checks and fourteen disposable Thor filesystem/launch fault groups pass. The
bridge and fixture compile. Initial local test-load errors (matcher/import) and
an Android API-name correction are retained with corrected passing logs; no
assertion or deadline was relaxed. Packaged Lynx BIOS/game/state acceptance
remains pending. Four other selected cores remain unimplemented; PR #4 stays draft.

## Beetle Lynx artifact preparation — 2026-11-07

Four unmodified Android ABI archives identify Beetle Lynx 1.24.0 source
`fcdefcf`. Source/archive/library hashes, ELF identities, Android-only system
dependencies, original Android recipes and component notices are retained,
including Handy, Blip_Buffer and libretro-common terms. Local inspection verifies
each archive and embedded revision; an upstream NDK rebuild is not claimed.
No BIOS is bundled. Firmware/session implementation and packaged Lynx acceptance
remain pending; this artifact preparation enables no new application route.

## Rooted Jaguar device acceptance and independent core CI — 2026-11-07

Build 1079 (`675ab8b`) passed Jaguar Setup and Tempest 2000 launch/input. Normal
Quit published its native 128-byte EEPROM as primary 239. The real menu check
found that RetroArch 1.22.2's bundled Virtual Jaguar 2.1 metadata disables states,
despite the reviewed 3.11 core providing them. The correction uses the frontend's
documented metadata override in the disposable session configuration only for
the exact reviewed ABI/payload hashes. Unknown cores retain the inherited policy;
standalone metadata/preferences are untouched.
Clean analysis, all 657 Flutter tests (one existing native-host skip) and all
50 rooted-session regressions pass. The initial sandboxed test harness could not
bind its loopback socket; the native rerun passed without changing tests.

Build 1080 (`855e6a6`) passed the corrected native menu, manual Save/Load State,
normal Quit/sync and fresh Play. Both the 128-byte EEPROM and 80,783-byte state
restored byte-for-byte; Load State resumed the saved level-start scene with
score 0 and three lives. The original display preference was restored before
final primary 241, retaining the state. All 22 earlier additional-core progress
files, eight GBA/SNES files, 19 managed native files and 13 original standalone/
managed files stayed unchanged. Ten cores, thirteen bindings, both accounts'
distinct earlier histories and journal cleanup pass; 86 scoped log lines have
no warning/error. No completed level, Memory Track or cross-device gameplay
claim is made. See the [exact device evidence](docs/android-retroarch-jaguar.json).

All application jobs and five packages passed run `42422129526`. In the separate
Mesen run `42422129552`, all four native libraries built and uploaded, but x86's
Nix installer post-job diagnostics request timed out and its old bundled promise
handler crashed. The workflow now invokes the same pinned installer directly
with its supported diagnostics opt-out before Devbox. Build/test steps, deadlines
and failure handling are unchanged; workflow lint passes. Corrected run
`42424364865` passed all four native jobs and every post-job step. Application
run `42424365012` passed all checks and all five packages. The original failed
job/log is retained. The current macOS package passes archive, input-fingerprint
and source/extracted deep strict all-architecture signature checks. Five selected
cores remain pending; PR #4 stays draft.

## Rooted Jaguar cartridge source increment — 2026-11-07

Independent Jaguar Setup downloads Virtual Jaguar 3.11.0 directly from its
official tagged four-ABI release with pinned payload hashes. Exact source,
upstream build recipes, ELF dependencies and component notices are recorded;
the firmware-array provenance boundary is explicit and no release binary or
boot-ROM array is mirrored. Settings version 11 retains versions 1–10 and
earlier connections. Cartridge/ZIP staging, raw EEPROM and matched states use
the existing Dart supervisor and journaled native file boundary. Jaguar CD
remains deferred; earlier size limits are unchanged.

Clean analysis, all 655 Flutter tests (one existing native-host skip), 61 focused
checks and thirteen disposable Thor filesystem/launch groups pass. The native
bridge and fixture compile. All four official assets pass a real production
download/ELF check. Packaged Jaguar gameplay remains pending; five other
selected cores remain research. See the [scope and walkthrough](docs/android-retroarch-cores.md#jaguar-cartridge-source-increment).

## Rooted NES/Mesen device acceptance — 2026-11-07

Current source adds independent NES Setup using the four-ABI Mesen build retained
at `7a0fb0a`, with exact source `0102910` and original compiler records/notices.
Version 10 preserves earlier connections. Raw/ZIP `.nes/.unf/.unif` cartridges,
desktop-compatible SRAM and matched states use the existing profile/game
supervision and recovery. Earlier resource limits remain unchanged; FDS disks
and HD packs have no new acceptance.

Clean analysis, all 649 Flutter tests (one existing native-host skip), 58 focused
checks and thirteen disposable Thor filesystem/launch groups pass. The native
bridge and fixture compile. All application CI jobs and five packages passed.
Build 1077 (`1ecf544`) passed normal NES Setup, Zelda slot-A SRAM restoration,
gameplay/input and manual-state reload at the cave entrance. Journal-installed
SRAM/state hashes match the published checkpoint; the running core changed SRAM
before readback, so live SRAM byte identity is not claimed. Final Quit published
primary 238 and retained the manual state. All earlier saves/settings, nine core
hashes, twelve platform bindings and both accounts' distinct earlier histories
remain intact; 51 reviewed log lines contain no warnings/errors. An apparent
graphics problem was an inconsistent image preview, disproved by identical PNG
bytes and pixel checks; no graphics behavior was changed. Six other selected
cores remain research. See the [device evidence](docs/android-retroarch-nes.json)
and [scope and walkthrough](docs/android-retroarch-cores.md#nesmesen-source-increment).

## Pinned Android Mesen build preparation — 2026-11-07

The exact Mesen 0.9.9 source archive and recipe/license inputs are retained.
A separate four-ABI CI job builds that source using the privately staged,
already licensed NDK 29.0.14206865. It records source/tool/output hashes,
compiler logs and ELF dependencies before any runtime download pin is accepted.
Source inspection, three owning regressions, analysis and workflow lint pass
locally. All four ABIs passed native compilation in CI run `42416669733`; their
checksums, ELF identities, Android-only dependencies, original logs/records and
component licenses are retained. A ZIP-method metadata label was corrected
against the actual archive without rewriting historical build records. Mesen
gameplay remains pending; that build-preparation increment enabled no app
behavior. The subsequent source increment is recorded above.

## Rooted Nintendo 64 device acceptance — 2026-11-07

Current source adds independent N64 Setup, pinned four-ABI Mupen64Plus-Next
delivery with its actual Android GLES3 filename, raw/ZIP cartridge staging up
to 64 MiB, the full 296,960-byte native save and 32 MiB states. Earlier cores'
limits remain unchanged. Version 9 settings retain earlier bindings; core-aware
file mechanics and original platform records retain recovery behavior.

Clean analysis, all 642 Flutter tests (one existing native-host skip), 51 focused
Dart checks and thirteen native Thor filesystem groups pass. The final 42-test
root suite also passes after the limit helper cleanup. Native checks include
exact 64 MiB staging, oversized refusal, full SRAM and interrupted large-state
recovery. Build 1073 (`d30e81f`) passed normal N64 Setup, Super Mario 64 rendering,
analog movement/jump, EEPROM-backed audio-preference synchronization and manual
gameplay-state reload. The complete native save/state restored byte-for-byte;
final Quit restored STEREO and synchronized without changing the gameplay state.
All earlier saves/settings, eight cores, eleven bindings and both accounts'
distinct earlier histories remain intact. The reviewed 81 log lines have no
warning/error; all CI jobs passed. No completed-star or controller-pak gameplay
claim is made. See the [device evidence](docs/android-retroarch-n64.json) and
[concrete scope](docs/android-retroarch-cores.md#nintendo-64-source-increment).
Seven other cores remain research.
The separate Windows diagnostic revision `cf75b58` passed all CI jobs; native
readiness was 1,770 ms. The earlier failure's cause remains unknown.

## Sega cartridge device acceptance — 2026-11-07

Build 1069 (`f00df30`) passed the three downloaded Sega ZIP launches, Sonic 3
gameplay/manual-state reload, Phantasy Star in-game SRAM/state reload and
Defenders of Oasis Continue/state reload. Build 1066 verified Chaotix rendering,
menu and title-state reload, without claiming ordinary SRAM or completed 32X
gameplay. Native cleanup, seven core hashes, ten platform bindings and all prior
save/settings preservation checks pass. Both accounts' earlier histories remain
distinct; Sega used the original account. See the [exact scope and
receipts](docs/android-retroarch-sega.json).

The preceding ZIP sections record the failures and corrections that led to
1069; their pending status is historical. All five current packages and
macOS/Linux/native Android checks passed. The separate Windows updater fixture
missed its unchanged eight-second readiness deadline with a live helper and no
output/install log. Its cause remains unresolved; the failure has not been
retried, skipped or masked. PR #4 stays draft; eight other cores remain research.

## Rooted cartridge ZIP preparation — 2026-11-07

Build 1067's first ZIP check exposed the native adapter's library-only source
guard. The follow-up keeps that guard and separately validates a normalized
cartridge inside the exact session transaction on both sides of the root mount
namespace. Foreign transactions, filenames, traversal and links are refused.
The bridge and native fixture compile; JVM path checks and eleven disposable
Thor filesystem groups pass. Packaged ZIP acceptance remains pending.

Build 1068 passed that private source handoff, then exposed the launch adapter's
separate exact-filename check. The follow-up accepts the unchanged archive stem
with the validated extracted extension and retains core/game/profile/configuration
checks. The complete production launch validator is included in the disposable
Android fixture, with raw/ZIP routes and wrong filename, game, core and profile
cases. Packaged ZIP acceptance remains pending.

The updated bridge and fixture compile; all twelve Thor fixture groups pass,
including the actual launch validator. The previously passing 638-test Dart
suite is unchanged by this native-only correction.

Sega catalogue checks found ordinary single-cartridge ZIP downloads, which the
earlier rooted handoff refused. Current source validates ZIP structure and
extracts privately in Dart before the existing native cartridge staging. It
requires exactly one supported cartridge, keeps the archive's save/state stem,
retains the 32 MiB cartridge limit and bounds archives/expanded content to 64 MiB.
The downloaded game stays unchanged. Durable staging records cover cleanup after
a lost native reply. Focused regressions pass for nested names, cleanup retry,
ambiguous/unsafe entries, oversized payloads and corrupt extraction. Analysis
and all 638 Flutter tests pass, with one existing native-host skip; the focused
39-test root suite also passes with a lost native staging reply. Packaged ZIP
gameplay remains pending.

## Rooted Sega cartridges — 2026-11-07

Current source adds independent Genesis, Master System and Game Gear Setup via
Genesis Plus GX, plus 32X via PicoDrive. Four-ABI downloads pin retained artifact
`db5b758`, corresponding source, submodule provenance and notices. Version 8
settings preserve earlier connections. Uncompressed cartridges use the existing
raw SRAM/state contracts and journaled profile/game boundary. Genesis Plus GX's
larger library uses bounded streaming; other core download limits stay unchanged.

Clean analysis and all 635 Flutter tests pass with one existing native-host skip.
The production bridge compiles and all eleven Thor filesystem groups pass,
including Sega cartridge staging and the large-core faults below. Packaged Sega
gameplay is pending; the other eight cores remain research. See the
[core walkthrough](docs/android-retroarch-cores.md#sega-cartridge-increment).

## Large Android core transport — 2026-11-07

The next remaining-core prerequisite streams native core inspection/staging with
a 96 MiB bound, a small ELF header and descriptor identity checks. Cancellation,
writer exclusion, exclusive publication and interrupted-link recovery remain.
The bridge compiles; all eleven filesystem groups pass on Thor. The separate
80 MiB fixture also passes directly through ART with an asserted exact 32 MiB
heap, including cancelled-copy retry, a forced timestamp tie/source replacement
and a destination appearing before publication. No additional core delivery or
gameplay support is claimed by this native prerequisite.

## Rooted Atari 2600 and TG16 cartridges — 2026-11-07

Current source adds independent Setup for Stella and Beetle PCE Fast with pinned
four-ABI archives and exact source notices. Version 7 settings preserve existing
connections. Uncompressed Atari `.a26`/`.bin` and TG16 `.pce` use the existing
journaled native boundary, raw PCE SRAM, state-only Stella progress and
build-matched states. No disc/firmware or compressed-content acceptance is added.
Clean analysis and 628 Flutter tests pass with one existing native-host skip;
the bridge compiles and ten real Thor filesystem groups pass in disposable
storage. Build 1062 passed normal Setup, Adventure state upload/reload and
Neutopia's in-game File Cabinet SRAM plus manual-state round trip. All five
installed cores, six platform bindings and prior progress/settings were
preserved; native temporary files were removed. See [scope and
provenance](docs/android-retroarch-cores.md#atari-2600-and-tg16-cartridge-increment).

## Remaining rooted RetroArch cores — 2026-11-07

PR #3 merged as `e92c584` after the GBA/SNES and offline-profile checks below.
The next branch starts with GB/GBC through Gambatte: independent platform setup,
immutable four-ABI archives, SRAM/RTC and exact-build states. Version 6 settings
retain GBA/SNES connections; session and swap receipts retain the original
platform for recovery. Native staging accepts the concrete uncompressed GB/GBC
extensions and bounded SRAM/clock selectors.

Analysis and all 623 Flutter tests pass, with one existing native-host skip. The compiled
production bridge and nine native filesystem fault groups pass, including real
Thor SRAM/RTC selection and GBC staging in disposable storage. All PR build jobs
passed. Build 1061 passed normal GB/GBC Setup, Crystal SRAM/RTC/state upload and
reload, and separate Tetris/Crystal state histories for both accounts. All prior
GBA/SNES progress and standalone settings were preserved; temporary native files
were removed and the original account remains selected. Other cores are
researched, not yet implemented. See [scope, device evidence and remaining
boundaries](docs/android-retroarch-cores.md).

## Offline activation, rooted save states and SNES — 2026-11-07

Current source adds explicit saved-profile activation during transport outages,
persisted per-account allow/deny receipts, identity-checked reconnection and
immediate refresh-token rotation persistence. Read-only credential failures and
online auth/game rejection remain distinct from connectivity. Home exposes
offline status and retry; game access is checked before launch effects.

Rooted RetroArch now supports GBA/mGBA and SNES/Snes9x with independent setup
bindings, fixed versioned four-ABI core downloads, SRAM and build-isolated
states/thumbnails. Descriptor transport avoids Binder payload limits; the Dart
transaction retains original native metadata and old state provenance during
core-change recovery. Missing working files retain recovery. Ordinary save
formats stay compatible with the desktop contracts.

Clean analysis and all 619 Flutter tests pass, with one existing native-host skip.
CI for runtime `c614999` passed on Windows, Linux and macOS and built all five packages. Eight native
fault groups passed on the Thor, including large descriptor transfers, bounded
inventory and interrupted state publication. Build 1057 passed packaged checks
with both accounts: offline restart/activation, queued GBA state isolation,
reconnection, older save/state restoration, automatic Snes9x setup, and separate
SNES SRAM/state upload and in-emulator reload. Existing original SRAM and
standalone settings were preserved. Final inspection found retained temporary
session configurations. The follow-up journals their hashes before publication
and removes only matching owned files, with interrupted publication, edited-file
and lost-cleanup-reply regressions. Build 1058 passed the packaged cleanup check
with GBA/user 2 and SNES/user 3: both states loaded, generated configurations
were removed, and all 19 existing managed native files stayed unchanged. Both
accounts remain synchronized on the Thor, with the original account selected.
See the [walkthrough and scoped device
evidence](docs/android-root-access.md#offline-profiles-rooted-states-and-snes--2026-11-07).
The current [macOS package](build/releases/Broomm-macOS-offline-states-snes-preview.zip)
is **24,349,989 bytes**, SHA-256
`09129651e6ea162379b99b1620373af9f42bfc6929a6926a2b73c27466a4fe41`.
Source/extracted deep strict signatures, ZIP integrity and all seven universal
Mach-O payloads pass. It is ad-hoc signed, not notarized. Exact revisions,
artifact fingerprints and results are in the [portable evidence](docs/android-offline-states-snes.json).

## Rooted Android reliability checks — 2026-11-07

The installed build 1054 passed Thor checks for live-writer exclusion, offline
save capture and reconnect, durable restart recovery, denied/regranted root,
revoked-root recovery, a real changed-device/changed-cloud conflict and exact
original-save restoration followed by in-game file-list verification.
Standalone configuration stayed byte-identical. Two authenticated accounts
used separate native saves; an inactive account's queued upload stayed paused
until its owner was selected. Seven current native fault groups also passed in
disposable Android storage. Known-profile activation after an offline restart
is an identified product gap, distinct from pending-save durability. See
[the device record and limits](docs/android-root-reliability.md).

## Unified Android setup and versioned mGBA — 2026-11-07

Android retains compact cards with the desktop **Set up / Verify setup**,
**Remove**, **Open emulator** and **Set as default** actions. Setup guides
installation and first open, requests root and provisions mGBA for GBA
RetroArch, or guides the existing shared-folder grant. It resumes from package
readback and verifies resources before publishing a fresh root connection.
Only configured platforms participate in default selection. Optional APK
imports and explicit reinstall remain inside Verify setup.

The four reviewed mGBA archives are mirrored under
`vendor/android/mgba/0.11-212-7a12d6d` with original hashes, MPL license and
exact source provenance. Download URLs pin artifact commit `c6156ac`, retained
by tag `android-mgba-0.11-212-7a12d6d`. These are the previously tested bytes.
The installer retains ABI, checksum and exclusive publication checks.

The owner selected external-app uninstall and configuration clearing for
Remove. Android owns uninstall confirmation. A durable removal record blocks
play while the result is uncertain. Confirmed absence permits cleanup of
connections, legacy provider registrations and defaults. Cancellation retains
setup, and interrupted cleanup is idempotently resumable. Broomm's saved
progress and game content are retained.

Analysis, 54 focused tests and the full 605-test Flutter suite pass, with one
existing native-host skip. The Android bridge and device regression archive
compile. The isolated Activity fixture passed on the Thor and verifies intent
construction, cancellation/readback, late callbacks and the folder-permission
request-code collision fix. It captures intents in a test Activity. The owner
subsequently accepted the packaged setup/removal flow on the Thor with build
1054. Device logs confirmed uninstall, official APK installation, mGBA setup and
a fresh root connection matching RetroArch's new UID. PR #2 merged as `f4857e0`.

## Emulator first-open guidance — 2026-11-07

The owner confirmed that opening RetroArch separately restored the normal menu.
The installation and save-folder dialogs now ask players to open each Android
emulator once, finish its first-run setup and permissions, then close it before
playing from Broomm. Rooted RetroArch retains its resource-readiness check.
The owner requested keeping this source change for the next feature build.

## Standard RetroArch first open on rooted Android — 2026-11-06

The owner confirmed the build 1052 controller fix and reported missing
settings icons and a pixelated font. The Thor's APK matched the official
RetroArch 1.22.2 arm64 download by SHA-256. The APK included the menu resources,
while the installed stock menu directories were empty. Direct gameplay skipped
the normal Android launcher that initializes RetroArch's bundled files.

Rooted GBA setup now offers RetroArch's standard first open when bundled menu
resources are missing. Direct play checks readiness before creating a game
journal or synchronizing saves. The user can open RetroArch from that screen
and retry play after quitting. The package installer and configured custom
asset directories are preserved. The Kotlin bridge compiled, the disposable
resource check passed on the Thor, and focused Dart tests verified that
incomplete setup creates no game journal and can be retried. On 2026-11-07,
the owner confirmed that opening RetroArch separately restored its normal
appearance. The Broomm prompt still needs packaged-device acceptance. See
[the first-run walkthrough](docs/android-root-access.md#automatic-mgba-setup).

## Cold RetroArch controller profiles — 2026-11-06

Build 1050 downloaded and verified mGBA on a fresh Thor and launched Minish Cap.
The owner reported the Odin fallback notice and that Back no longer opened the
menu. RetroArch's standalone configuration was empty and the default profile
directory had no files. The APK contains the Odin Controller profile for
8224/273, including Back as Menu Toggle. F1 opened the menu over ADB and the
owner closed RetroArch and confirmed sync before the second clean uninstall.

The rooted launch now stages Android profiles from the verified installed APK
under a build-specific Broomm directory when the default profiles are missing.
It uses that directory in the generated session config and preserves explicit
controller preferences. The owner confirmed this works on the Thor with
build 1052.

## Automatic mGBA setup on rooted Android — 2026-11-06

The owner confirmed the older Minish Cap save loaded in-game. PR #1 merged into
`main` as `f7ffa1a`. The Thor's RetroArch package and app-owned private and shared
data were removed before the new cold-install test.

The GBA card can now use the existing root service to inspect the installed
RetroArch ABI and reuse a compatible mGBA. If the core is missing, Dart verifies
the selected Libretro ZIP and stages the checked payload in Broomm's private
storage. The root service revalidates ABI, identity and closure before exclusive
publication. A missing standalone configuration uses RetroArch defaults with
Broomm's isolated session overrides. Cold setup and gameplay on the Thor are
pending. See [source provenance and the setup walkthrough](docs/android-root-access.md#automatic-mgba-setup).

## Verified RetroArch closure on rooted Android — 2026-11-06

The GBA session verifies RetroArch is idle before starting without a prompt.
The bound root service observes the verified package UID and identifies the
launched process using its PID and kernel start time. On return to Broomm, it
matches the observed process to Android's exit history and checks for a live
writer before save capture and restoration. A normal exit allows automatic
sync. A running process leaves the session active. Unknown and interrupted
exits keep recovery available, with unclean progress kept locally for review.
Shared-folder sessions use the existing explicit confirmation.

## Compact Android emulator settings and independent GBA binding — 2026-11-06

Android emulator cards show the app, a short status and compact actions.
Setup instructions remain in the dialogs. **Inspect root access** is a
single page action with an installed-emulator picker when needed.

Settings version 4 stores the GBA root binding separately from the shared
folder. Existing version 3 root bindings load into the new slot, preserving
their package and recovery identity. GBA prefers its root connection, and
other RetroArch systems retain their shared-folder route. Disconnecting GBA
root saves returns to the configured folder and retains progress. Regressions
exercise both layouts, legacy settings migration and the page action.

The Android pre-launch screen separates **Sync and play** and **Back** by 12
logical pixels. A widget regression checks the gap between the touch targets.

## Root connection reuse and Thor save verification — 2026-11-06

The owner confirmed Minish Cap gameplay and sync on build 1042. Broomm's
completed swap journal records a changed 8 KiB save. RomM save 199 was
uploaded and downloaded for verification, the previous emulator file was
restored, the staged ROM was removed and the active journals cleared. The
standalone save hash still matches its original value. Loading save 199 in a
subsequent gameplay session remains unverified.

Build 1042 starts a Magisk shell for each privileged call. The follow-up
starts the existing non-daemon root service lazily and keeps its binder for
the Broomm activity, including emulator handoff. Each request still verifies
package identity and uses the same deadline and file lock. Connection loss
reports failure without replaying an uncertain operation. Activity destruction
releases the binding. See [the device check](docs/android-root-access.md#root-connection-reuse--2026-11-06).

The owner confirmed the notification fix on build 1043. After an initial
permission failure, one service startup served 18 successful operations
through play and sync. Broomm uploaded and verified RomM save 203 and cleared
the active journals. The cancelled macOS baseline check was requested again.

## Rooted GBA launch handoff — 2026-11-06

The owner reported a black screen and an Android not-responding dialog on the
Thor with build 1040. RetroArch 1.22.2 received Broomm's `content://` ROM URI
and stopped during startup. Broomm downloaded existing RomM save 180 for ROM
2338, installed it for the session and captured the same 8,192 bytes after
closure. This establishes a download and unchanged capture. The game did not
run, so a new save upload and in-game restore remain unverified.

The rooted GBA route now stages the selected verified `.gba` as a private,
read-only native file and passes that path to RetroArch. It bounds the transfer
to 32 MiB and checks the staged bytes before handoff. The save journal records
the staging identity before the copy and removes it after confirmed closure
and save restoration. Earlier journals are still recoverable. Dart regressions
and the disposable native file harness passed. See
[the Thor launch evidence](docs/android-root-access.md#thor-launch-failure--2026-11-06).

Build 1041 exposed two integration errors before it could hand off the game.
The app passed an absolute library path across a namespace boundary, and the
recovery call omitted the staged ROM checksum. The app now sends a validated
library-relative path, which the service resolves in its own namespace. The
recovery call passes the journaled checksum and can finish an existing restored
swap. An isolated launch on the Thor loaded the actual ROM by native path and
initialized mGBA, video and audio. The corrected packaged handoff and a
changed-save round trip remain pending.

## Rooted Android GBA ordinary-save route — 2026-11-05

The owner installed mGBA, saved RetroArch's configuration and selected The Minish
Cap (RomM ROM 2338). A verified ROM-only test copy and owner-created save establish
its actual 128 KiB `.srm` under `RetroArch/saves/mGBA`; the active configuration
is external `Android/data`, outside the previous adapter's candidates. The
standalone test save, existing macOS save and remote RomM progress remain intact.
Automatic Android core download inside Broomm is now an explicit subsequent
setup requirement; manual mGBA setup is temporary.

The owner approved libsu **6.0.0 core/service** after the recorded dependency
comparison. The modules are strictly pinned, restricted to their JitPack group,
hash-verified through Gradle, and accompanied by bundled license/source notices.
A non-daemon bound root service performs only package-bound filesystem operations;
Dart retains save plans, session leases, profile/cloud decisions and recovery.
The native service keeps an OS lock through its actual effects, bounds requests
and payloads, rejects unknown access/path/identity observations, preserves native
ownership/mode/SELinux labels, flushes staged data and directories, and resumes
interrupted staging/publication using the Dart journal's operation token.

**Connect GBA root saves** explicitly verifies the installed mGBA core and current
configuration before persisting a separate root identity. GBA sessions use exact
ordinary-save selection and generated configuration under the emulator's private
`files/Broomm/<profile>/<content>` boundary. Standalone shared-storage saves are
not adopted or overwritten. Existing save journals own snapshot/install/capture/
restore, including denial and interrupted writes. Save states, other rooted
emulator routes and automatic core installation are not implemented by this slice.
Read-only root inspection and existing folder connections remain available.
RetroArch receives its frontend startup extras. The shared-I/O lock now resolves
Android's trusted framework filesDir alias while still refusing linked children.

Five new Dart cases pass for explicit/persisted setup and profile boundaries,
ordinary-save capture/restoration with metadata, and interrupted/revoked access
with identity refusal. A missing previously installed working save retains
recovery and cannot become an empty upload. Same-named games use distinct
local working paths based on content identity, with separate profile readback. The Kotlin bridge compiles. The actual file primitives
pass an isolated root harness on the Thor: replacement and metadata restoration,
changed/linked paths, interrupted stage/link publication, expired requests and
a held production lock excluding a separate Android process. Fixture files were
removed; no emulator save was used by that harness. These results do not yet
establish in-app launch or a real RomM round trip. The owner subsequently
confirmed the packaged Binder/core/config connection in build 1038 after
reopening Broomm. A follow-up obtains Magisk permission before registering the
libsu binding, reports startup phases and refuses late replies. It also unifies
the root and app transfer-lock path, initializes the inode as the app, and fixes
the launcher/provider library boundary to the actual `files/broomm/library`.
Native path/lock regressions pass; the updated APK still needs device checks.
All **581 Flutter tests** pass (one existing Linux-only skip on macOS), static
analysis and workflow/shell lint are clean, and Kotlin compilation plus native
inspection/lock regressions pass. The new lock cases accept the trusted Android
filesDir alias and reject linked child paths. The fresh universal macOS archive
is [Broomm-macOS-rooted-gba-preview.zip](build/releases/Broomm-macOS-rooted-gba-preview.zip),
24,323,563 bytes, SHA-256
`50a88c76a8e9bebb2b5bc17458669ca6dbe214edb845c55676cebdf87b5c5442`.
ZIP integrity and source/fresh-extraction deep/strict/all-architecture signatures
pass; all seven Mach-O payloads are universal. It remains ad-hoc signed, uses
normal Application Support and disables development self-updates. PR APK and
in-app device acceptance remain separate checks. Actions run
[42122253927](https://github.com/Broomm/broomm/actions/runs/42122253927)
passes every check/package job for `2efaba2`. Its verified APK build 1038 is
installed on the Thor for the packaged root-connection check; it precedes the
additional missing-save guard. No Broomm progress/recovery existed before the
approved reinstall, and the standalone Minish Cap hash remains unchanged. See the
[implementation and walkthrough](docs/android-root-access.md). Final application source `bcc0f07` passes all checks and
packages in [run 42127441352](https://github.com/Broomm/broomm/actions/runs/42127441352).
Its hash-verified APK **build 1040** is installed on the Thor; owner launch/save/
sync acceptance is pending. The reinstall again confirmed no Broomm progress
or recovery data beforehand.

## Magisk root-inspection namespace correction — 2026-11-05

The owner confirms successful RetroArch installation through build 1035 and
an explicit Magisk grant to Broomm. Root inspection still failed: Android's
isolated app namespace hides the other app's directory despite UID zero.
The exact command was reproduced read-only on the Thor under Broomm's UID and
namespace: inherited namespace fails; Magisk's command-local global namespace
(`su -M`) returns complete RetroArch owner/mode/SELinux metadata. The adapter now
uses that option, preserving package/user/path verification and bounded output,
cancellation and timeout. It never changes root-manager policy or emulator files.

Fixed stage codes distinguish unreadable request, unverified root identity,
hidden/unresolved directory and metadata failure. Dart logs allowlisted codes
without exposing platform diagnostics. Native regressions cover those refusal
boundaries; the exact updated device script returns exit 62 in the isolated
namespace and a complete report in the global namespace. This is native script
evidence. The owner subsequently confirmed **Read-only inspection completed**
inside Broomm build **1036** on the Thor with Magisk. This completes the first
read-only root-inspection acceptance gate for this device/frontend combination;
mGBA core/save-path verification and a real save round trip remain pending. See the
[device evidence](docs/android-root-access.md#thor-magisk-namespace-failure--2026-11-05).

Local evidence and build results are under `.tool-cache/android-root-failure/`.
All 576 Flutter tests pass (one existing Linux-only skip on macOS), static
analysis is clean, native process regressions pass and the Android bridge
compiles with its two existing updater deprecation warnings. The current
[universal macOS archive](build/releases/Broomm-macOS-root-namespace-preview.zip)
is 24,328,539 bytes, SHA-256
`be387ddec322a9bdaeb916e16c76586035795e3247a1cdb2004590e080ef6a9c`.
ZIP integrity and source/fresh-extraction deep/strict/all-architecture signatures
pass; all seven Mach-O files are universal. Version `0.1.16-dev` remains ad-hoc
signed with normal Application Support and disabled development self-updates.

## Android app-namespace APK alias correction — 2026-11-05

The owner reproduced `android-emulator: Invalid downloaded APK` on build 1034.
Its app log confirms another complete transfer and immediate path rejection.
The previous correction fixed the missing `broomm` component but did not account
for Android's isolated app mount namespace: read-only `/proc/<pid>/root` and
`nsenter -t <pid> -m -- readlink -f ...` show `/data/user/0` is a symlink to
`/data/data` inside Broomm, while the ADB root shell sees a directory. The earlier
shell-only canonical-path observation did not establish the app's view.

The downloaded APK validator now resolves only the framework-supplied files
root. It accepts the exact logical or canonical staging filename, rejects
traversal/foreign paths and any linked component below that root, and returns
the canonical file for package inspection and the one-file provider grant.
Failure messages identify the rejected boundary without exposing account data.
No application-storage migration or save-path change is made. Regression cases
reproduce the trusted root alias, canonical grant readback, file/directory links
under the aliased root and a foreign user's staging path. Native JVM checks and
Android bridge compilation pass (the two existing updater warnings remain).
The new alias regression fails against the previous validator and passes with
the correction. All 28 affected Flutter tests pass. The current universal
[macOS archive](build/releases/Broomm-macOS-android-path-alias-preview.zip) is
24,328,539 bytes, SHA-256
`30291d5245ce431ff60403cae99031ed3e5fd94732c5ac2e274e70112efeddb3`.
Archive integrity and source/fresh-extraction deep/strict/all-architecture
signatures pass; all seven Mach-O files are universal. Version `0.1.16-dev`
uses normal Application Support, ad-hoc signing and disabled development
self-updates. Updated APK installer acceptance still requires device execution.

Evidence and build logs are under `.tool-cache/android-apk-rejection/`.

## Android downloaded APK handoff and visible feedback — 2026-11-05

The Thor's installed PR build 1033 successfully requested install permission;
the owner granted it and the OS app-op confirms `allow`. Read-only inspection
of Broomm's own log shows two complete RetroArch APK downloads (183,956,821
bytes each), then immediate handoff failure. Native code and the content
provider expected `files/android/apks`, while ShellStorage and the downloader
use `files/broomm/android/apks`. Both native consumers now share one validated
staging-path check. Foreign/nested paths, links, traversal, missing/empty files
and the existing size/name constraints remain rejected.

The Install and Install APK actions now open an installation dialog with
permission guidance, transfer progress/cancellation and persistent failure
feedback with retry/close. Previously these appeared only above the long
settings list, outside the owner's GBA viewport. Successful OS handoff closes
the dialog without claiming package installation; existing readback owns that
decision. Native handoff errors now include their platform reason in phase logs.

Regression checks exercise the production JVM path validator and the actual
scrolled settings card's permission, transfer, handoff, failure/retry, imported
APK failure and cancellation feedback. All **575 Flutter tests pass** (one
existing Linux-only skip on macOS), static analysis is clean, JVM path checks
pass and the Android bridge compiles with only the two existing updater
deprecation warnings. Workflow/shell lint pass. The current universal
[macOS archive](build/releases/Broomm-macOS-install-handoff-preview.zip) is
24,328,544 bytes, SHA-256
`b7c786b9fb6fe14559328d22d7f74a5b8763600b5fa62bcb683eb340b72bb34f`.
ZIP integrity and source/fresh-extraction deep/strict/all-architecture code
signatures pass; all seven Mach-O files are universal. Version `0.1.16-dev`
remains ad-hoc signed, uses normal Application Support and disables development
self-updates. Logs and the source-bound package receipt are under
`.tool-cache/android-install-handoff/`. Read-only device inspection also confirms
the staging directory has the expected canonical path on the Thor.
The updated Android installer handoff still needs native
acceptance; no emulator save writes or root-save round trip are claimed.

## Android emulator install permission — 2026-11-05

After PR #1's APK was installed on the Thor (Android 13, user 0; Broomm
0.1.16/build 1032), the owner found only Install/Install APK on the GBA card.
Read-only ADB inspection confirmed no RetroArch package. The root action is
intentionally installed-app-only; install permission does not control discovery.
The owner requested automatic guidance when Broomm lacks APK-install permission.

Emulator installation previously relied on the system installer's missing-source
dialog. Install and Install APK now check permission before a transfer/picker,
request Broomm's per-source settings only when needed and resume the chosen action
after OS readback. Denial, timeout, closure and revoked handoff remain failures,
without a new pending default or false installation result. Granted permission
is reused; store handoffs are unchanged. Dart retains the installation workflow;
the Kotlin adapter only owns OS permission inspection/settings activity results.
The card wording now explicitly says **Emulator app not installed**.

Three regression cases cover grant/reuse/store bypass, denial/unknown status
without effects, and concurrent requests/failure/retry. The existing download
case now checks permission before transfer. Thirty-one focused Flutter cases,
analysis and Kotlin compilation pass locally (only the two existing updater
deprecation warnings). Native permission grant/denial and resumed installation
remain owner/device acceptance. See the [walkthrough](docs/android-installation-and-saves.md#install-flow).

The full local suite passes **572 tests** (one existing Linux-only skip); after
the final concurrent-store exclusion correction, analysis and all 31 affected
cases pass again. The fresh universal
[macOS preview](build/releases/Broomm-macOS-install-permission-preview.zip) is
24,325,544 bytes, SHA-256
`10526ac97dc71f676f1e4c13a3862c669d7bbe16d267ef76933f4491db2d8717`.
ZIP integrity and source/fresh-extraction deep/strict/all-architecture signatures
pass; all seven Mach-O files are universal. Version `0.1.16-dev` remains ad-hoc
signed, uses normal Application Support and has development self-updates disabled.
Logs and the source-bound packaging receipt are retained under
`.tool-cache/android-install-permission/`. No device permission was changed;
the Android 13 app-op inspection reports its default state. The new Android
permission flow still requires the updated PR APK and owner/native acceptance.

## Rooted Android: first implementation increment — 2026-11-05

The owner selected the Thor running Android and GBA for the first real save
round trip. Emulator Settings now provides **Inspect root access** for installed
emulators. A separate explicit request invokes a bounded read-only Android
adapter. It verifies the selected enabled package/launcher, signing/build
observation, current Android user, resolved private data-directory boundary,
UID/GID, mode and SELinux label. Reports are temporary; no root save connection,
privileged save write, lifecycle probe or successful cloud status is inferred.
Denial, unavailable access, cancellation, timeout and incomplete/mismatched
observations remain visible. Connected-folder sync is unchanged.

The adapter uses existing Android/JVM APIs and a fixed `su` inspection script;
no root library, manager, service, native payload or SDK pin is added. Workflows
and future save transactions remain in Dart. The [implementation record](docs/android-root-access.md)
includes the alternatives, commands, effects, verification and remaining
acceptance. ADB inspection found no connected device. The Thor's Android/root
manager, installed RetroArch/mGBA, save-path correspondence and real upload /
restore / in-game load still need native evidence before progressing to writes.

Local analysis is clean; **569 Flutter tests pass**, with one existing Linux-only
test skipped on macOS. The 37 focused Android cases include six new root-flow
regressions. Kotlin bridge compilation passes with the two existing updater
deprecation warnings; JVM process regressions and workflow/shell lint pass.
Android APK creation stops at **No Android SDK found**. No Android native root
execution, root-manager compatibility or save round trip is claimed.

The fresh [universal macOS preview](build/releases/Broomm-macOS-root-inspection-preview.zip)
is **24,325,487 bytes**, SHA-256
`b96d9c9f05d2cc7f472787c3a8f60440f87944591f4af933454bad2cb4bf25cc`.
Archive integrity and source/fresh-extraction deep/strict/all-architecture
signatures pass; all seven Mach-O files contain ARM64 and x86_64. Version
`0.1.15-dev` uses production Application Support, ad-hoc signing and disabled
development self-updates. It does not provide Android runtime acceptance.

The following checkpoint describes the preceding published release; it does
not include this working-tree increment.

**Checkpoint — 2026-11-05:** the owner deferred further Linux ARM64 work and
requested committing/pushing the current implementation to generate a release
build. [v0.1.15 is published](https://github.com/Broomm/broomm/releases/tag/v0.1.15)
from `79ef7e8`, with [every release gate and all five packages passing](https://github.com/Broomm/broomm/actions/runs/42053405473).
Preserve the implemented ARM64 packages, kernel confinement, launcher
input fix and emulator display-preference correction. Eden startup/shutdown and
Azahar dual-screen failures remain unresolved; no custom Eden build or added Qt
SDK is authorized. Physical melonDS window-width acceptance remains open.

The next milestone is **Android through a root-backed access route**, starting
with device/root capability and selected-emulator storage/lifecycle inspection,
then one real save round trip before expanding the roster. This is an adopted
direction, not implemented root support. Existing Android APK acquisition and
connected-folder workflows retain their stated scope and native-verification
gaps. No new root dependency or root-manager choice is made by this checkpoint.
See [the staged work and acceptance](docs/android-installation-and-saves.md#next-milestone-root-backed-storage-access).

Checkpoint validation on macOS: static analysis, formatting and workflow/shell
lint pass; the main Flutter suite passes 561 tests, with one Linux-only GIO
case skipped on this host. The two full-size save cases pass separately, and
the current macOS universal release app builds successfully. Logs
and JSON reports remain under `.tool-cache/checkpoint-*` and
`build/test-results/checkpoint-*`. Native Linux, Windows and Android release
checks remain separate CI results; these Mac checks do not establish Android
root support or resolve the deferred Thor gameplay failures.

The first [checkpoint release run](https://github.com/Broomm/broomm/actions/runs/42046704526)
builds all five targets successfully and passes macOS/Windows checks plus native
macOS acceptance. Publication is blocked by Linux checks: the pinned Devbox CLI
download failed with curl exit 22, and independently scheduled kernel/sanitizer
fixtures reached the new direct-namespace assertion. The optional backend's
probe had checked namespace creation without checking mount capabilities.
Ubuntu can permit the former while denying the latter. The fixture now probes
mount privilege independently, reports the unavailable operation, and retains
mandatory automatic confinement plus all save-boundary assertions. Any actual
production sandbox setup failure still fails with its backend/errno visible.
This changes test capability detection, not application confinement or emulator
behavior. The corrected hosted run above passes Linux kernel/sanitizer and
full-size save checks plus the other release gates. No
dependency pin, host security setting or acceptance threshold is changed.

The Thor gameplay investigation reproduces Eden/Smash and Azahar crashes
without Broomm's input bridge or process supervisor. Single-core Eden survives
bounded startup checks but still hangs in the owner's retry; it is not a
verified workaround. Azahar's failure follows its Vulkan
second-screen lease path. Neither has confirmed gameplay acceptance from this
investigation. The owner will configure fullscreen in the emulators. Broomm
now preserves the existing native fullscreen/windowed settings and removes
the unnecessary PlayStation `-nofullscreen` arguments. Forty affected Flutter
tests pass on each of macOS and native ARM64 Linux; analysis is clean. melonDS
window width still needs owner verification in the original launch flow.
See [the findings and limits](docs/thor-gameplay-investigation.md).

The owner's next Eden launch hung after scheduler assertions at 4.549 s,
with the process alive and consuming about three CPU cores. Runtime logs
confirmed NCE and multicore still enabled. The bridge stayed responsive but
native readiness/pause remained unknown; startup-failure feedback is still a
gap. This was a read-only diagnosis, with no live settings or progress changes.

The next owner retry confirms single-core NCE active for Captain Toad 1.4.2.
Native pause is acknowledged, then the first-launch/shutdown path stalls; the
owner also cannot close normally. Private Desktop Mode controls reproduce the
paused-exit problem. A native-Stop prototype and skipping controller
reconfiguration do not resolve it. No production change from those probes is
deployed. The owner approved the [project-local GDB plan](docs/eden-native-debugging.md)
after its initial approval-review rejection. Pinned GDB 15.1 is provisioned for
native ARM64 diagnosis, with its Devbox recipe and lock retained in the project.
The later Gaming Mode probe runs the actual `GameSession` workflow and reproduces
the paused-close timeout. GDB-started comparisons capture a native lock cycle:
the CPU thread waits for the process-list mutex owned by the shutdown thread,
while native close waits for that shutdown. Single-core JIT and two private
close-order prototypes still fail. The stock GCC build also crashes Smash;
an unpaused Captain Toad startup/close comparison succeeds, without gameplay
acceptance. An Eden process-list patch is prepared and passes application to the
pinned source, but is not compiled or deployed. On November 5 the owner declined
the custom Eden build and stopped that investigation; no additional Qt SDK or
modified Eden is authorized. The subsequent Azahar investigation is also
deferred at the checkpoint above. Nine temporary Eden
profile roots were removed; live bridges and all 291 current application build
inputs remain unchanged. See [native evidence and the rebuild proposal](docs/eden-native-debugging.md).

The Thor launcher performance investigation found synchronous evdev descriptor
closes blocking the UI thread during its two-second discovery scan. A measured
scan took 315.61 ms. Linux navigation now filters non-gamepads using sysfs and
owns discovery/polling/teardown in a dedicated Dart isolate. The same-device
Thor event-loop comparison reduced the maximum gap from 285.915 ms to 9.212 ms,
with no gaps above 33 ms after the fix. Native macOS/ARM64 input races and
seventeen related Flutter regressions pass; packaged Gaming Mode visual/input
acceptance remains owner testing. See [evidence and preview](docs/linux-input-performance.md).

The Thor setup investigation found that its Armada kernel disables Landlock;
both verified AppImages failed before extraction. A kernel-only user/mount
namespace fallback is implemented in the native write policy. Native ARM64
confinement, lifecycle, lock, daemon-drain, cancellation and SDL/control fixtures
pass on the Thor. The actual melonDS and Azahar AppImages extract successfully
in 0.37 s and 1.58 s, and both CLI startup checks exit normally with private write
protection active. Four fixed native components are installed in its closed
Broomm copy, with the originals backed up and all user data preserved. Full UI
setup, gameplay and physical dual-screen/controller acceptance remain owner
verification; a new GitHub release has not been published. The ARM64 standalone expansion adds Dolphin, Eden, DuckStation, ARMSX2,
RPCS3 and PPSSPP with architecture-specific packages, hook maps and inventories.
ARMSX2 selects its 4K/16K package using the running kernel page size. All six
install and resolve private profiles on Thor. Native GC/Wii/PS1/PS2/PSP
controller/pause/reconnect lifecycle checks and RPCS3 PUP import pass. Analysis
and 64 related Flutter regressions pass; PS3/Switch game and physical acceptance
remain separate. See [the ARM64 evidence](docs/linux-arm64-standalone-audit.md).

Eden's Ally investigation found two defects: interleaved stdout/stderr could
prevent cold initialization from observing the loaded title, and signed 64-bit
UUID formatting restored cloud progress under an invalid native account folder.
The parser now separates pipes; desktop/Android Eden encode account IDs directly
from bytes. Thirty-five targeted tests and analysis pass. The actual copied
Ally BROOMM snapshot restores with matching hashes under the corrected account.
An isolated native Eden/Smash launch reaches Pause and exits normally. The current
macOS preview is packaged and signature/archive verified. After the owner closed
Broomm, the live Ally folders were repaired under session/writer locks with
verified save readback and all displaced directories retained for recovery.
Linux deployment and subsequent Gaming Mode gameplay remain pending. See
[evidence and save-preserving repair](docs/eden-save-account-repair.md).

Linux ARM64 has separate managed melonDS and Azahar cards for
the upstream DRM-leasing builds. AppImage provenance, ARM64 SDL interop and
physical acceptance gaps are recorded in [Linux standalone integration](docs/linux-standalone.md#ayn-thor-dual-screen-feasibility).

The Linux ARM64 setup recipe selects the published Broomm RetroArch 1.22.2
frontend and 15 Libretro AArch64 cores. Linux executable/core checks use the
selected architecture, and the normal platform card installs its one requested
core. Frontend inventory and package digests match the upstream release
manifest. The audited nightly core snapshots contain AArch64 ELF libraries. The real
setup workflow downloaded the frontend and NES/SNES cores into disposable
storage and verified one shared frontend and separate core installations.
Armada OS launch, controller input, saves and Gamescope handoff still need the
Thor test. The six additional standalone ARM64 integrations and their acceptance scope are
recorded in the ARM64 audit above.

In Steam Gaming Mode on the Ally, the RetroArch bridge recorded the menu
request and hid its window while Steam still tracked the launcher process.
Gamescope sessions now gate input immediately but wait for Broomm to map
before hiding the emulator. Resuming waits for emulator visibility before
hiding Broomm. Native Linux window-gate checks and 31 targeted Flutter tests
passed on Linux and macOS. The owner confirmed the installed preview fixed
the overlay handoff in Gaming Mode on the Ally.

Linux defaults to an owner-only local credential store for RomM and
SteamGridDB. The keyring is opt-in and selected at process startup. The
local store does not call Secret Service. Existing keyring entries remain
in that backend. Sign in once after switching to a store with no credential.
Native Linux checks verified restore from a separate process, profile isolation,
file permissions, and symlink rejection. Nineteen targeted Flutter tests passed
on Linux. The portable preview was installed on the Ally at its existing Steam
shortcut path, with the previous bundle retained beside it. Gaming Mode restore
was reported working during the owner's initial Gaming Mode testing.

The desktop settings overlay opens on the existing R3 + Select chord and uses
launcher controller events to navigate between Controller pairing and Close
game. Start resumes with a single press. The first action receives focus once
the pause settles. Closing uses session shutdown and progress finalization.
The pairing screen retains its separate hold-Start behavior. Analysis and 33
targeted tests on each of macOS and Linux passed. The macOS archive and its
signature were verified after extraction. The Linux preview was staged on the
Ally and its runner dependencies resolved. The owner later confirmed the overlay worked in Gaming Mode with the
window handoff fix above.

The owner confirmed Broomm's window stacking on an ASUS ROG Ally X in Steam
Gaming Mode on Bazzite. KDE also showed the application launcher icon after
refreshing its index. On Bazzite 44.20260921.0 (Kinoite), Broomm 0.1.10 reported
failed credential publication while keeping the authenticated session. The
user bus reached KDE's `ksecretd`, which returned zero collections and no
default alias. That build needed a default unlocked wallet for persistent sign-in.
The GNOME comparison host had an unlocked default `login` collection and two
Broomm credential items despite no manual keyring setup reported by the owner.
The owner later created a KDE wallet and reported that Broomm sign-in storage worked.
See [the KDE setup and verification steps](README.md#run-broomm).

Gaming Mode recheck on the same Bazzite build found a Gamescope Wayland session
started through SDDM autologin. Broomm used the normal user bus. The Secret
Service name was absent and not activatable directly. The installed KDE
compatibility alias tried to start `ksecretd` without a display and Qt aborted.
Starting the existing daemon with Broomm's Gamescope XWayland display context
registered Secret Service and found the user's default wallet in a locked
state. The owner did not see the first native unlock dialog despite its X11
window being mapped. A second probe verified that KDE can attach the native
modal dialog to Broomm's X11 window, and the owner confirmed that it was still
invisible. The diagnostic daemon was in a different process group from Broomm.
The temporary daemon and its hidden prompt were stopped. The follow-up used a
temporary Steam launch wrapper inside Steam's reaper chain. It started KDE
Secret Service with the Broomm display environment, confirmed both processes
shared the Steam cgroup, and requested the unlock dialog with Broomm as its
parent. The original Steam launch options were restored and verified after
startup. The prompt timed out and the wallet remained locked. The transient
provider was stopped after the test. A shared Steam cgroup by itself did not
produce a successful unlock in this run.
On the repeat launch, the owner confirmed the Steam-scoped dialog was visible.
Focusing KDE's password field did not open Steam's keyboard automatically.
The owner opened the keyboard from Steam's side menu and unlocked the wallet.
The user bus then reported it unlocked, and Broomm logged profile activation.
The diagnostic prompt wait expired before that manual unlock. The provider
still accepted the password afterward. A candidate for automatic keyboard
display is SDL's Steam keyboard URI. The Ally follow-up found KDE's mapped
modal and submitted its bounds relative to the Broomm window. Steam logged
execution of the URI, KDE reported prompt completion and an unlocked wallet,
and Broomm logged profile activation. The owner confirmed the initial keyboard
covered the password field. A follow-up reserved a narrow region at the
bottom of the game viewport. The owner confirmed that this worked, KDE reported
the wallet unlocked, and Broomm logged profile activation. The original
shortcut options were restored after each launch. The diagnostic provider
lives with the launch wrapper. A session-wide unlock lifetime and placement
on other display configurations remain unverified.

Steam Windows CI fixture correction (2026-11-03): run 41692492424 failed one
Windows test because its expected path mixed separators, while the resolver
correctly returned a native canonical path. Build and analysis succeeded.
Construct the expected file with a native file URI; keep exact path/directory
assertions and exercise both native/mixed inputs, literal metacharacters, Unicode
and actual file readback. No production behavior, skips or timeouts change.
The 17 related Steam tests pass on macOS and Linux, along with analysis; native
Windows verification belongs to the correction's GitHub run. See the
[failure evidence](docs/add-to-steam.md#windows-ci-fixture-correction).

Add to Steam (2026-11-03): Settings → Application has a desktop-only,
controller-navigable CEF action for the running Broomm copy and approved bundled
Steam artwork. SDK-only direct loopback transport rejects discovery/handshake
redirects and remote/ambiguous contexts. Current-account receipts, a stable OS
lock and retained native creation jobs support retry without duplicate creation.
Fresh native detail subscriptions avoid Steam's stale unsubscribed cache; bounded
publication/readback handles its asynchronous overview updates. Actual Linux
Steam created app ID 3861238242 and verified all four artwork hashes, with the
same ID on repeat. Per the owner's explicit permission, enabled this test
installation's CEF flag and reopened Steam; the product action does neither.
All 539 applicable macOS and 470 Linux Flutter tests pass, as does analysis and
the Linux release/dependency audit. Mac/Windows Steam, visual artwork, physical
input and Big Picture/gamescope remain separate acceptance. See
[workflow, API audit and limits](docs/add-to-steam.md).
The owner reported the feature working on 2026-11-03, without specifying further
device/compositor coverage. Re-running either shortcut action refreshes its
managed entry; replacing the executable at the same path preserves both shortcuts.

Eden Linux reconnect correction (2026-11-03): the owner's Smash disconnect and
re-pair reached native Resume, then Eden exited 255 with a fatal Wayland
duplicate commit-timer timestamp. An isolated same-game comparison reproduces
that error on the first reconnect with actual Qt Wayland; XWayland passes three
replacement-source cycles, live logical input, one/two/one players and normal
shutdown. Eden alone now selects child `xcb` when DISPLAY is available, through
the shared Play/Open emulator boundary. The unforced production-policy native
check passes the same sequence. All 453 Linux and 522 macOS Flutter tests,
analysis and Linux release/dependency checks pass; physical/Bazzite and
Wayland-only acceptance remain separate. A new Linux preview preserves the
running owner app and its data. See [diagnosis, evidence and retest](docs/linux-eden-reconnect.md).
An extra fresh-storage/immediate-close Broomm smoke exposed a separate
Mesa/Flutter raster-thread SIGSEGV; its cause remains unresolved and it is not
included in the passing Eden/native checks. The earlier preview passed that
same close check. The core trace and limitation are recorded with the evidence.

Linux launcher and reconnect follow-up (2026-11-03): first committed/pushed the
previous working tree as `7a1cade`; all jobs and publication in release run
41576682638 succeeded before new work began. Settings now has Application on
every host and Linux-only Install to Launcher, generating a current-user XDG
Desktop Entry and existing icon for the current executable. Optional async GIO
custom-icon metadata targets only that executable. Generic controller recovery
races no longer let late resume/hide completions overwrite disconnect pairing,
and a disconnect supersedes a pending menu. Three held-boundary regressions fail
before the fix and pass after it. Native follow-up after SSH returned passes
450 Linux tests (22 existing platform skips), 519 macOS tests (one Linux-only
skip), analysis, GTK host compilation/recovery, Linux app build/dependency audit,
and isolated real-app startup/graceful close. GIO's early executable lookup
rejects percent paths before expansion; installation now fails before publication
with move/retry guidance, alongside Desktop Entry's prohibited equals sign.
The verified Linux preview is deployed to Downloads without replacing/stopping
the owner's existing app. GNOME visual checks remain owner acceptance.
The owner reports most Linux systems validated and working; Bazzite/Big
Picture is planned for November 4 and remains unverified. See
[implementation, sources, walkthrough and limits](docs/linux-launcher-and-reconnect.md).

The two preview entries immediately below describe their original November 2
delivery state. Their code is now included in the successful `7a1cade` CI run.

Setup throughput follow-up (2026-11-02, uncommitted preview): downloaded emulator
packages retain one archive checksum and structural/ELF checks; verified packages
no longer receive repeated per-file hash scans. Linux metadata, copying and
payload downloads run outside the UI isolate. RetroArch card/Home setup selects
one platform core with a shared frontend. Default firmware, save/state, artwork,
setup, APK and application-package downloads now share the background I/O
approach; custom transports keep their existing behavior. Eden's native NCA
staging reports bytes, and immutable add-on content uses durable metadata-bound
receipts after its first verification, preserving ownership and interrupted
publication checks. Saves remain outside that cache. A real Linux Smash test also corrected Eden's
cwd/user precedence, blocking Wayland recommendation and disabled native console
identity output; real title load, virtual port assignment and pause/resume pass in nine seconds.
All 508 macOS and 438 Linux tests pass (22 existing Linux skips); current preview
archives/signatures are verified, without committing or pushing.
See the
[measurements, verification and test-build walkthrough](docs/setup-throughput.md).


Linux setup corrections (2026-11-02, uncommitted preview): official rolling
Libretro core downloads no longer require historical archive sizes/hashes.
Explicit setup records actual library identities and selects them durably;
restarts retain those selections and states remain build-specific, including
SNES. Linux updates preserve executable TAR modes, and native installation uses
a private executable helper even when an older updater lost its mode. All nine
standalone installations pass with that broken source mode; fresh upstream
RetroArch setup and native ABI loading pass for all fifteen cores. Reset all
emulators removes managed installations/settings while retaining local progress,
console identities, installed game content and pending sync, as clarified by the
owner. All 496 macOS and 427 Linux tests pass (22 Linux platform skips), with
independent kernel/sanitizer/bundle checks. Preview packaging and owner testing
are separate from commits/CI publication. See [reproduction and walkthrough](docs/linux-setup-repair.md).

macOS CI controller-test correction (2026-11-02): the hosted native test read
shortcut events after fixed 50 ms run-loop waits and missed the first Y event.
Controller tests now acknowledge each native press/release and its queued main
work before exact assertions. A held callback-queue regression also covers
release and re-press; the two-controller Shift case retains its semantics.
All eleven native macOS tests pass locally, with no skips. Application behavior
and workflow requirements are unchanged. See the
[diagnosis, reproduction and verification scope](docs/github-releases.md#controller-callback-synchronization--2026-11-02).

Windows CI artwork fixture follow-up (2026-11-02): the macOS native job now
passes on GitHub. The rerun exposed an asynchronous fixture-cleanup race on
Windows: disposal started closing the download lock without awaiting it before
storage deletion. Cleanup now drains downloads/cloud work, with two production
lock reacquisition cases for live and disposing models. All 19 targeted macOS
artwork/version/queue cases pass; Windows verification remains the hosted job.
See the [shutdown record](docs/github-releases.md#windows-artwork-fixture-shutdown--2026-11-02).

Linux standalone milestone (2026-11-02): Linux x64 adds bundled Dolphin, RPCS3, Azahar, Ryubing, melonDS, DuckStation, PCSX2, PPSSPP and Eden recipes. Managed installation, private profiles, native SDL/Qt/debugger pause/input, independent Open emulator, firmware/add-on staging and existing progress adapters are wired. Nine production installations and two profiles each pass. Native controller/lifecycle checks cover GameCube/Wii (all four Wii layouts), 3DS, DS, PS1, PS2, PSP and PS3 homebrew; PUP/CIA imports pass. Kernel/process/protocol/ABI regressions and independent sanitizers pass. Switch runtime requires owner-configured keys/firmware or explicit permission for key export; physical input/gyro, Steam/gamescope, new standalone native cloud round trips and managed ARM64 remain separate acceptance. See [versions, native evidence, walkthrough and limitations](docs/linux-standalone.md).

Linux download throughput correction (2026-11-02): native Flutter HTTPS file
transfers were limited to about 2.3 MB/s on the UI isolate while the same raw
consumer reached 38–57 MB/s on a background Dart isolate. Default RomM game and
add-on transfers now use independent worker I/O with bounded progress, drained
cancellation and confirmed writer closure/exit. Uncertain writers retain private
stages and stable game/session locks until restart. The compiled small-file
benchmark improves from 2.26 to 11.85 MB/s over HTTPS; curl confirms 51.84 MB/s
over Tailscale and 75.03 MB/s over LAN HTTP. All 478 macOS and 410 applicable
Linux tests pass (21 existing Linux skips), with clean analysis/formatting.
Fresh macOS signatures/archive and Linux dependency/archive checks pass. No
network settings or owner data changed; full-game post-fix speed remains owner
acceptance. See [measurements, scope and builds](docs/linux-download-throughput.md).

Linux RetroArch milestone (2026-11-02): Linux x64 now selects its own bundled
setup recipe and installs the released frontend and fifteen pinned cores. Dart
ZIP staging, metadata-bound launch verification, private profiles, public SDL3
input interposition, pause/menu/disconnect, Landlock writes, GTK close/recovery
and independent no-game configuration are implemented. The owner selected
RetroArch first, then standalone emulators. Native Wayland/Mesen execution proves
input/remap, pause, native SRAM/state capture/upload/restore against the test
server, repeated launch, independent configuration and graceful real-writer
recovery. Kernel/ASan/UBSan and production recovery checks pass, including a
Btrfs device-identity correction. All 474 macOS and 406 applicable Linux Flutter
tests pass; 21 existing Linux platform skips remain. Physical/Steam/gamescope,
other-core gameplay, standalone Linux and Linux ARM64 acceptance remain separate.
The owner's running app/download/data were preserved; only project-contained
SDK caches and disposable fixtures were created. See [walkthrough and evidence](docs/linux-retroarch.md).

All-emulator pause follow-up (2026-11-02): the remaining desktop adapters now
preserve emulator-native pause/resume instead of enforcing Running during play.
The shared native transition covers Qt, native-core, F5 and Astris routes;
RetroArch uses explicit, identity-checked network transitions. Eden preserves
an existing pause while changing controller sockets. Real macOS checks pass
for RetroArch's released frontend with an original synthetic core, Ryubing and
Astris with Super Smash Bros. Ultimate, and the DuckStation regression. Twenty
targeted Flutter cases, three C scenarios with independent ASan/UBSan, analysis
and workflow lint pass. Other native gameplay and physical/other-host checks
remain pending; implementation and verification are distinguished in
[the adapter record](docs/emulator-pause.md).

DuckStation native pause correction (2026-11-02): Broomm's Sony pause bridge
no longer interprets every native pause during gameplay as a request to Resume.
An explicit gate release owns one pending resume; ordinary polling observes
native pause/resume while pairing/disconnect gates continue enforcing Pause.
The old behavior is reproduced with real DuckStation/Mega Man X4; the fixed
native run passes polling, active-route publication, native resume, explicit
gate release (including a quick menu transition) and disconnect cases in a copied private profile. Three C cases
pass normally and under ASan/UBSan, ten existing Flutter cases pass, analysis
and workflow lint pass. Universal bridges and a fresh macOS application are
built; exact archive/signature evidence and remaining native-host limits are in
[the correction record](docs/duckstation-pause.md).

Argosy Android workflow research (2026-10-30): the owner rejects the mandatory
manual save-folder flow as the desired experience. A deeper audit of Argosy
2.27.3 at `68f1368b61707f8c4ad001b89eb095a705a46143` distinguishes its
embedded LibretroDroid frontend/core downloader from external RetroArch, traces
APK installation, automatic save-path discovery, session/cloud sync and RomM
BIOS distribution, and identifies vendor-specific storage access limits.
External-app discovery is proposed within the current design; an embedded
frontend is an unadopted architecture option. No app behavior, dependency,
emulator or production progress changed; native Android execution was not
performed. See [findings and tradeoffs](docs/argosy-android-workflow.md) and the
[pinned evidence inventory](docs/argosy-android-workflow.json).

MMJ shared-folder saves (2026-10-30): Android MMJ now connects the shared
`citra-emu` tree with persistent read/write access, explicit private-storage
warnings and per-profile private saves. SessionLease and a durable copy/restore
journal surround native title-data/extdata swaps; standalone saves and states
are restored after capture. The normal BROOMM history/import/backup/offline
contracts apply to ordinary saves. Denied grants, outside writes and interrupted
publication preserve copies; an explicit keep-folder resolution can finish an
uncertain session without further upload. MMJ states and CIA installation are
still missing. All 440 main Flutter tests and two separately scheduled full-size
save tests pass, including five new MMJ save/recovery cases. Static analysis and
Android Kotlin compilation pass. These remain distinct from unexecuted Android
device acceptance. See [setup and recovery](docs/mmj-shared-saves.md).

Measured Windows full-card test budget (2026-10-30): after the native updater
fixture passes independently, Windows reports a separate PS2 cloud round-trip
timeout. Its retained phase trace completes all five workflow phases in 51.182
seconds, exceeding the generic 30-second test limit. Only that full-card
integration case now has a 90-second budget; native card sizes, readbacks,
assertions and worker-drain teardown are retained. See
[timings and scope](docs/github-releases.md).

Windows updater test supervision (2026-10-30): the native PowerShell cancellation
fixture runs in its own mandatory Windows step, separate from parallel Flutter
tests, with unchanged eight-second deadlines. It reports early process exit,
bounded output and the installer log instead of only a missing checkpoint.
Portable regressions cover early exit and live-writer readiness. No application
updater behavior changes; native Windows execution is checked by CI. See
[reproduction and scope](docs/application-updates.md#windows-native-cancellation-fixture-2026-10-30).

Installed Switch launch correction (2026-10-30): the package-selection preflight
now reads the installed receipt and existing native package checkpoint instead
of requiring the lightweight saved game metadata to contain a downloadable RomM
manifest. Existing generations remain usable by both profiles without a remote
manifest request. A missing generation resolves real remote file identities
before its first import; failed, incomplete or mismatched responses retain the
installation. Legacy update/DLC folders are excluded from base-game selection
even without API category fields. See [reproduction and verification](docs/switch-installed-launch.md).

Astris/Citra MMJ follow-up (2026-10-29): Astris 1.0.32+2398e7c80 adds managed macOS 15+ ARM64 Switch launch, private preferences/accounts, native controller/pause interop, ordinary-save ZIPs and independent update/DLC ownership. Native checks cover live remap/menu/disconnect, shutdown, save export/import and package publication/reuse/removal. At that milestone Android Citra MMJ added package/activity discovery, installation and GamePath launch, with progress/CIA adapters missing. The 2026-10-30 shared-folder follow-up above implements ordinary saves without relying on MMJ's incomplete private-storage provider. Physical Astris input/gyro, Android runtime and other-host acceptance remain separate. Defaults are configured-only and successful setup selects the newly installed emulator. See [walkthrough and evidence](docs/astris-and-citra-mmj.md).

Updater preparation correction (2026-10-29): the production 0.1.2 → 0.1.3
failure is reproduced with a progress callback holding a native receive port.
Both worker closures unintentionally captured the UI callback. Dedicated
path-only worker scopes now keep UI/logging resources on their owning isolate;
checksums, extraction, locks, cancellation and publication checks remain intact.
Unexpected failures identify their phase and log an error type/OS code without
stringifying sensitive callback graphs or HTTP URLs. All **424 Flutter tests**
pass (422 ordinary plus two separately scheduled full-size save cases), including
three new regressions and native macOS replacement/rollback fixtures. Real public
0.1.3 preparation passes with the original failing callback and in compiled
ARM64 and Intel/Rosetta runtimes. The compiled probes stop before production
replacement. Existing broken updaters need one manual app replacement; the local
0.1.3 recovery build enables later GitHub updates. Other native hosts and the
owner's production upgrade remain separate acceptance. See
[recovery, evidence and commands](docs/application-updates.md#update-preparation-correction-2026-10-29).

Automatic core delivery and running macOS icon (2026-10-27): all twelve frontends and all fifteen RetroArch cores now have bundled HTTPS recipes; normal setup needs no companion pack or JSON import. Seven available official Libretro core builds replace the old offline dependencies, with retained legacy fingerprints and explicit-setup-only selection. Ordinary saves remain shared across core upgrades; incompatible states have physically separate frontend/core-hash folders and exact-build cloud identities. The 55-case targeted suite, native fresh setup/restart and ABI checks, thirteen game/state sessions, BIOS-core save checks and four additional cartridge/arcade native-data round trips pass. All ten macOS native app tests pass, including restoring the bundled infinity icon after a placeholder and retaining the current icon when its resource is absent. Startup assigns the icon directly; the owner's original Dock/cache trigger remains unproven and actual Dock appearance needs owner confirmation. See [walkthrough, versions and scoped evidence](docs/retroarch-public-cores.md).

RetroArch release adoption (2026-10-27): the bundled macOS ARM64 recipe now downloads Broomm/retroarch v0.1.0 with its exact ZIP, executable, SDL3 and complete 29-file inventory. All five published desktop artifacts/manifests were verified; this does not expand the existing managed core/bridge host boundary. Previous selected frontends and old setup packs retain their exact identities, profile paths and state naming until explicit setup. The release uses private native state paths after a real `-S` regression was diagnosed and corrected. The 52-case targeted suite, native public delivery/restart, thirteen supplied game/state checks, four BIOS-based platform routes (Lynx, Saturn, 3DO and Dreamcast) and SNES pairing/pause/remap pass, exercising all fifteen current cores. Seven remaining offline cores have an updated companion pack; eight retain direct tested downloads. The fresh macOS app/archive and extracted signatures pass. See [current distribution and host limits](docs/retroarch-distribution.md) and [exact fingerprints, retained failures and artifacts](docs/retroarch-release-adoption.json).

Launch/quit recovery (2026-10-27): repeated whole-ROM hashing has been removed from Ryubing/Eden save discovery and launch. Native title observations bind to the installed publication's server/ROM/file identity and file metadata; old checksum records and saves stay intact. The owner's 14.64 GB Smash installation now takes 11.113 ms for read-only receipt/identity lookup, with no ROM payload read. Explicit save actions cancel/drain idle sync instead of refusing it as a game. Launch cancellation includes cold-start children and retains the lease until writer exit. A pinned Ryubing early-quit race now waits for confirmed native pause before close. Quit acknowledges immediately, displays shutdown phases and offers an explicit exit if work stalls; macOS also has a no-Dart-response fallback and verified surviving-writer recovery. **405 Flutter tests**, **8 native macOS XCTest checks**, the real Ryubing initialize/reopen/cancel fixture and AppKit process-identity checks pass. The current macOS ZIP passes archive and extracted signature checks. Owner gameplay and Linux/Windows/Android native recovery acceptance remain separate. See [details and retained failures](docs/session-recovery.md) and [source/build evidence](docs/session-recovery.json).

Saturn verification (2026-10-23): both owner-provided regional BIOS files now pass checksum verification and real RomM automatic provisioning/reuse in a disposable profile. The Legend of Oasis boots through native pairing, pause/live remap and normal exit. Internal backup RAM, backup cartridge and console settings pass cloud-fixture export/upload-readback/restore; native state creation/loading and exact-build snapshot restore pass. The [Saturn record](docs/saturn-verification.md) separates this macOS automated evidence from physical gameplay, cross-device and other-host acceptance. No application or bridge change was needed. The current matrix now has 17 of 18 additional RetroArch routes natively checked, with 14 ordinary native-data round trips plus the separately seeded 32X case; Jaguar CD remains owner-deferred. Earlier dated counts below are historical.

Pairing-format correction (2026-10-23): the main RomM client now accepts the actual eight-character alphanumeric API key pairing code, including lowercase/hyphenated input, and the onboarding hint uses the correct terminology. The tagged 5.4.0 generator/exchange supersedes the prose documentation's numeric example. Three new HTTP regression cases cover accepted forms, malformed input without network effects and rejected/expired exchange without retry. The HTTP/onboarding suites pass 22 tests and targeted analysis passes; [exact evidence](docs/pairing-code-format.json) records the source hashes and remaining native acceptance. The matching Switch keyboard/build/deployment evidence stays in the sibling companion; its version 0.2.2 was transferred with hash readback. No main desktop release binary was rebuilt for this correction.


Current expansion (2026-10-23): the [colored platform matrix](docs/platform-support-matrix.md) records **25 launch/ordinary-save adapters**, including 18 new RetroArch routes/14 pinned cores, plus Wii and Switch native package workflows and missing Switch firmware provisioning. Thirteen new cartridge/arcade routes have native game/state checks and six have native ordinary-save export/import checks; five optical/BIOS routes still need native media validation. PS1/PS2/PSP remain pending; PS4 has no built-in emulator while retaining ordinary browsing/downloads. The runtime pack remains macOS arm64. Earlier dated milestone counts below are historical. See [the expansion record](docs/retroarch-wii-switch.md) for exact verification and remaining scope.

The native Nintendo Switch companion has its own [implementation record](../broomm-nsw/IMPLEMENTATION.md), source, evidence and Devbox environment in the sibling `broomm-nsw` project. This document tracks the main Broomm application and shared integrations, including Switch emulation; console-specific implementation status belongs to the companion.

Latest inventory: the authenticated [platform matrix](docs/platform-support-matrix.md) records 29 platforms / 7,660 ROM records, seven implemented macOS platform integrations, 22 missing/research integrations and the package/cloud-save/state gaps. It proposes candidates without installing them. The [RPCS3 installer exit correction](docs/rpcs3-installer-exit.md) prevents the known post-install SIGABRT notification through the child-only native guard while preserving strict completion/output verification and real failures. Both real ARM/Intel package imports, guarded firmware import/reuse, five native guard checks and all 257 Flutter tests pass; final build evidence is in its JSON.

Current follow-up: [automatic first sync and PS3 recovery](docs/cloud-initialization-and-ps3-recovery.md) initializes installed-game cloud history automatically, exposes a locked download checkpoint read-only with Refresh, and replaces PS3 whole-directory ownership with journaled package-file ownership. Existing game-created data and replaced originals survive installation/removal. All 257 Flutter tests and two copied-data/queue integration checks pass. Source/release fingerprints and remaining native/owner checks are recorded there and in its JSON. The preceding [downloads and status](docs/downloads-and-status.md) milestone retains its scoped 247-test/native-loading evidence. L2 Shift / R2 Enter and the cancellation of window capture remain unchanged. Earlier milestones below are historical.

Updated 2026-10-22. The application implements queued RomM downloads, persistent Home entries, managed setup for six emulator engines with seven pinned macOS choices (including melonDS and alternate Intel RPCS3 through Rosetta), and Home → loading → controller pairing → gameplay. The [library/progress follow-up](docs/library-and-progress-followup.md) adds early artwork selection, a Downloads screen, the docked keyboard, PS3 firmware acquisition and PS3 add-on reconciliation. The current [save-history/ISO correction](docs/slotted-saves-and-ps3-iso.md) appends native timestamped versions in `BROOMM`, preserves earlier saves, keeps explicit imports/backups and supports encrypted PS3 ISO/adjacent-key boot. Guarded restore, offline retries and conflicts remain. Ordinary progress adapters cover SNES, GameCube, Wii, 3DS, PS3, DS and Switch; individual format/native-host limits remain explicit. Authenticated DS save transfer/readback is verified; real PS3 PKG import, physical-controller and cross-device gameplay acceptance remain pending. See [README.md](README.md) for testing steps and the current Mac build.

Read [PROJECT.md](PROJECT.md) for requirements, the [decision record](docs/decisions.md) for settled choices, and [architecture](docs/architecture.md) for the proposed implementation. Remaining implementation details live in [open questions](docs/open-questions.md); the initial questionnaire has been answered.

## RomM application slice

The default entry point now opens server setup, server-scoped profiles, a three-app console Home, Broomm settings and the RomM Game Store. Settings persist reduced motion, artwork visibility and page size. RomM 5.4.0 integration includes server validation, password OAuth with read scopes and managed-save write access (read-only roles can still browse), client token/pair-code login, account identity, platforms, paginated/searchable ROMs, details and authenticated same-server artwork. Reusable refresh/client tokens are saved per server/account through direct native secure-store adapters; passwords and OAuth access tokens are never persisted. Explicit profile selection restores authentication, switching retains it, and device sign-out removes it. Native macOS evidence and the unverified other-host adapters are distinguished in [the follow-up record](docs/remembered-signins-and-platform-settings.md).

Server/profile metadata uses locked atomic publication and readback. Context/query generations reject stale requests after searching or signing out. The Store uses real server data and reports unavailable catalogues. Verified downloads and receipts publish together and appear on Home, shared per saved server across eligible profiles. Home plays the supported formats through managed emulator copies and profile-private data. Emulator Settings imports the tested local builds through setup JSON. Named collection filters remain pending; the managed-save slice is recorded below; no Go code was imported.

Controller navigation uses geometric Flutter focus, native macOS GameController events, Dart Linux evdev/Windows XInput adapters and Android gamepad interop. Pointer/touch activates inline editing; keyboard focus requires Enter to edit and Escape returns to navigation on the same field. Controller activation opens the virtual keyboard. Emulator Settings uses spatial arrows/controller directions and ordered Tab traversal through expanded confirmation controls. Scroll reveal includes full cards, labels and view edges, and newer focus stops obsolete scroll animations. Mouse hover does not take focus. Only macOS compilation/native tests and Flutter action-channel/layout tests are verified here; Linux input permissions, Steam/gamescope, Windows and Android behavior require native execution. The previous local-ROM controller lab remains reachable through Broomm settings, or the explicit prototype run command. See [the slice walkthrough and scoped evidence](docs/romm-application.md) and [download/input details](docs/romm-downloads-and-input.md).

## Current evidence

The Intel RPCS3 follow-up adds a separate macOS PS3 choice/default, shared profile-owned PS3 data, isolated Intel compilation caches and universal C bridges. **234 Flutter tests pass** and static analysis is clean. Two real Rosetta launches of the supplied encrypted PS3 ISO pass injected pairing, pause/resume, live remap and normal close (312.316 s fresh cache; 183.080 s repeated launch). This is not a compatibility/performance comparison. Firmware and ARM-regression checks and final release evidence are recorded in [the scoped follow-up](docs/rpcs3-intel.md). [Flutter capture-library research](docs/flutter-window-capture.md) identifies a common WebRTC API plus native runtime, process-identity and gamescope limitations; no capture dependency or preview is implemented. Physical gameplay and other native hosts remain separate acceptance.

Latest keyboard/cache follow-up: **231 Flutter tests pass**, plus **14 focused widget/render checks** for the final shortcut badges. Two native macOS GameController snapshot tests pass for shortcut button callbacks and multi-controller held Shift. A separate native two-boot RPCS3 check preserves 204 PPU objects and 155 shader files on each launch, while measuring about 187 seconds to readiness; a stack sample and pinned renderer source identify repeated MoltenVK pipeline conversion. No graphics/cache setting or emulator binary was changed. Live loading-window capture remains a researched proposal with platform-specific permission/compositor requirements. See [the follow-up](docs/loading-preview-and-keyboard.md) and its JSON for scoped evidence and release metadata. Physical controller and other native-host acceptance remain pending.

The preceding save-history/ISO milestone passed **228 Flutter tests** with clean static analysis. Native macOS checks validated encrypted RPCS3 ISO/key boot through pause/pair/resume/exit, copied native save exports including Pokémon Ranger, real RetroArch writer/finalization, and Switch committed save/ZIP round trips. Authenticated RomM 5.4 DS transfer created a timestamped raw 262,144-byte `.sav` in BROOMM and verified readback without changing previous assets. Its release evidence is recorded in [the correction record](docs/slotted-saves-and-ps3-iso.md) and its JSON. Real PS3 PKG import, physical-controller play, cross-device gameplay and other native hosts remain unverified.

The preceding library/progress milestone passed 217 Flutter tests, offscreen desktop/compact renders and native macOS checks for melonDS, the six existing emulator session flows, RPCS3 firmware import/reuse, installer/orphan writer exclusion and Switch restore/native consumption. Its release/signature evidence remains in [the scoped historical record](docs/library-and-progress-followup.md). Entries below describe their own milestones.

| Item | Status |
| --- | --- |
| Product specification and general engineering guidance | Updated with confirmed owner decisions |
| PGCS reference audit | Source inspection only; no PGCS application-code import or Go helper |
| Teddy server/profile flow | Source and test inspection documented; no Teddy runtime/visual check |
| Initial emulator inventory | Thirteen concrete executable adapters and the supplied RetroArch core set identified |
| RomM baseline | 5.4.0 selected and confirmed by the public instance schema retrieved through the supplied HTTP proxy; authenticated DS native save upload/readback is now verified separately |
| Controller injection / desktop overlays | C bridge built and exercised in five private macOS emulator copies with supplied ROMs; see the [measured findings](docs/research/injection-validation.md). Renderer/fullscreen/physical-controller and Linux/Steam acceptance remain separate |
| Flutter app / Devbox bootstrap | Flutter 3.47.0/Dart 3.13.0 and pub lockfile; onboarding, Home/Store downloads, preferences and explicit text editing. Current checks are recorded in the [sign-in/platform follow-up](docs/remembered-signins-and-platform-settings.md); the earlier managed milestone passed 94 tests and all six native ROM sessions. The local controller lab remains; other native hosts remain pending |
| Managed setup and Home launch | Twelve pinned macOS choices and all fifteen selected RetroArch cores download through bundled HTTPS recipes, including RetroArch from Broomm/retroarch v0.1.0 and seven refreshed official cores. Normal setup requires no external pack or import. Prior recognized frontend/core installations remain usable until explicit setup. Ordinary saves are retained and incompatible states are physically isolated. Private extraction, cancellation, verified publication/reuse and inline review work without a checkout root. Other native desktop core/bridge packages, arbitrary newer builds and system-executable selection remain pending; see [delivery evidence](docs/managed-setup-downloads.md) |
| Host coverage | macOS/Linux first; Windows later; Android uses simple external-app handoff |
| Remembered sign-ins and platform settings | Per-profile secure refresh/client credentials, Enter/Escape editing, all-server-platform sections, default routing, inline setup and shared managed uninstall with retained profile data; see [scoped evidence](docs/remembered-signins-and-platform-settings.md) |
| Keyboard/controller navigation and motion | Animated full-card/field reveal, first/last-row scroll edges, spatial emulator actions with ordered Tab traversal, Home/header return paths, indexed lazy catalogue traversal, retained modal focus, scrollable descriptions and compact session screens, reduced motion and held-key activation guards; see [current checks and owner walkthrough](docs/navigation-and-motion.md) |

The 2026-10-22 cloud-save slice passed 201 checks in the final complete Dart/Flutter plus two native-check run. Separate targeted checks cover save conflict ancestry, state provenance/core identity and controller routing during pre-launch/finalization. macOS native file round trips and a real RetroArch writer/finalization check use isolated data and a fixture server; owner-authenticated transfers and cross-device gameplay remain separate acceptance. See [the machine-readable source hashes, commands and release evidence](docs/cloud-saves.json).

## Owner-requested controller prototype

This bounded prototype deliberately precedes server/Home/Store implementation. Flutter provides a static ROM library, player cards, joining/leaving/reordering, both face-button swaps and the same pairing widget before and during play. C bridges expose four virtual logical ports inside the selected emulator's existing SDL runtime, sample mapped physical gamepads there, neutralize logical input during menus, and detect R3+Select and assigned-device removal. A released-button barrier avoids forwarding the confirmation press into gameplay. Reconnecting devices must join again with their new session identity.

Dart owns assignments, concrete emulator configuration, private process launch and native acknowledgements. A parent coordinator lock and a native emulator-owned writer lock enforce one game, including after launcher exit. Each emulator gets persistent prototype-owned data; the original emulator installations and ROMs are write-protected. The app bundles both native dylibs. The fixture provisioning step is explicit, not an automatic emulator updater or setup.json implementation. Android's external-app-only requirement is preserved: no native Android bridge is introduced.

The overlay is an external Flutter window aligned over the game, using macOS window presentation. The owner clarified that Steam → Broomm → emulator in gamescope-based Game Mode is a central acceptance path. The [preliminary window/compositor review](docs/research/controllers-and-overlays.md#steam-big-picture-and-gamescope-preliminary-window-review) finds ordinary window stacking insufficient as an assumption; a gamescope-aware surface or drawing inside the game presentation needs a native experiment. No Linux/Steam acceptance is claimed. It is not proof of GPU interception or acceptance in all fullscreen Spaces. Physical pads, Steam, handhelds, real port gameplay, rumble, motion feel/calibration, Linux and later hosts remain separate verification. The native smoke suite uses real supplied games with in-process synthetic SDL sources; see its machine-readable record and [walkthrough](README.md). Do not conflate that with owner-performed input/visual verification.

Initial prototype testing caught and corrected premature Azahar pause acknowledgement before EmuThread creation, Ryubing title readiness assumptions, virtual-trigger range conversion, stale asynchronous bridge reads after exit, card layout overflow, and shutdown of paused emulators. Failed synthetic fixture shutdowns were cleaned up separately; the interactive supervisor has no force-kill path. A supported native pause acknowledgement is required before play/overlay confirmation. The final macOS suite passes all six supplied ROMs, including held-confirmation neutrality, child lock ownership and clean exits; eight Dart/Flutter tests pass. Exact source/build fingerprints and scoped evidence are in [prototype validation](docs/research/prototype-validation.json).

The owner's subsequent physical/visual testing found missing decorations, resizing, one Broomm renderer crash, RetroArch relaunch input failure, Switch pause failure, and four phantom GameCube controllers. Those observations exposed gaps in the original synthetic suite. The [reliability follow-up](docs/research/prototype-reliability.md) records the fixes and [new regression evidence](docs/research/prototype-regressions.json) separately. Window presentation preserves decorations/user frame; macOS uses Skia Metal to avoid the observed pinned-SDK Impeller crash. Session lifetime checks protect return from normal/error exit and stale asynchronous work. Command publication is serialized and a lost bridge invalidates pause knowledge while retaining its writer. RetroArch logical player indices and Dolphin console socket counts are now verified at the emulator boundary. Ryubing foreground activation and a scoped SDL2 GCController backend workaround address resume and a diagnosed relaunch deadlock with the attached Switch Pro controllers. That reliability milestone passed 16 Dart/Flutter tests; two native window tests pass, including 30 hide/show cycles. All six ROMs pass the updated foreground-handoff suite, and the controlled bridge outage recovers while retaining the emulator-owned writer lock. This does not complete physical gameplay, fullscreen or Steam/Linux acceptance.

The subsequent pairing redesign adds large vector controller testers, six-axis snapshots, family-based initial face orientation, L1+R1 join/Wii type, independent L3+R1 face switching, one-second Start/Select holds, progressive player cards and controller-driven scrolling. Face changes now swap both pairs. Wii uses emulated Wii remotes rather than Brawl's GameCube compatibility: Dart publishes private mode configuration; the pinned C bridge reloads Dolphin while paused and verifies selected extension/orientation before releasing input. Native testing covers all eight variants and mixed Nunchuk/Classic players in one Brawl session. An intermittent Azahar startup lock inversion was sampled and corrected by deferring only its controller event watchers, with bounded continuous-input coalescing and a deterministic nested-callback check. Protocol 3 prevents an old bridge from being accepted by the new app. Current automated Flutter checks pass 42 tests; see [pairing behavior and measured evidence](docs/research/controller-pairing-testers.md). Physical gamepad feel, actual Classic game actions, Linux/Steam and later hosts remain acceptance work.

The [responsiveness/loading follow-up](docs/research/pairing-responsiveness.md) adds a distinct initial loading state, protocol 4 input-discovery readiness and an Azahar loading-screen boundary before pairing appears. Motion bars hide when gyro is inactive. Emulator output decoding/rotation moves to a bounded in-process logging isolate; mapped-value repaint checks and cached native executable symbols reduce measured work. The current analyzer and 49 Flutter tests pass. Controlled debug measurements reduce four-card build p95 from about 23 to 12 ms and a 2 MiB log-burst event-loop stall from about 362 to 24 ms; higher observed RSS and unverified owner responsiveness remain explicit. See that follow-up for exact native results and source fingerprints; earlier milestones above retain their historical counts.

## Stage 0 — Establish the Dart/Flutter environment

1. Create a pinned Devbox environment, Flutter project, package lockfile and platform-aware doctor/build/check scripts. Project dependencies are managed; pre-provisioned Xcode/Apple SDK and Windows SDK/C++ hosts are approved. No OS package installation.
2. Keep provisioning, profile/server management, session coordination and synchronization in Dart. PGCS supplies researched behavior and emulator knowledge only. Optional C injection bridges ship precompiled after validation; do not add Go code or a helper service.
3. Establish macOS/Linux native build/check jobs first. Keep later Windows/Android targets visible without treating their missing hands-on acceptance as an unresolved priority decision.
4. Use the [captured RomM 5.4.0 instance schema](docs/reference/README.md) and capture sanitized authenticated contract fixtures when implementing the client. Public schema retrieval is complete; HTTPS transport and authenticated runtime behavior remain to be verified.

Acceptance: a fresh project environment resolves reproducibly; format/analyze/tests and available native builds run through documented scripts; packaged native dependencies load. Record exact OS/CPU/SDK versions and unavailable checks. New package choices still require concrete tradeoff review; Flutter/Dart and the no-Go boundary are already selected.

## Stage 1 — Server-first profiles and the controller-first shell

Implement [server → known profiles → Home](docs/profiles-and-servers.md), following Teddy's explicit activation, filtered profile tiles and focus behavior. Store servers independently of profiles, keep one active server/account, and reset clients/navigation safely during switching. Build Home with Broomm settings, Game Store and Emulator Settings before game installation, following the owner's updated three-app requirement.

Acceptance: two saved servers with overlapping account IDs/names stay separate; servers with no profiles survive restart; startup does not authenticate before explicit profile choice; busy/error/modal focus paths work with controller, keyboard and pointer/touch. Switches preserve queued progress and reject stale results. Fixture catalogue data must be clearly identified.

## Stage 2 — RomM catalogue and shared game installation

Implemented first download slice: authenticated per-file streaming, portable path checks, size/raw CRC verification, private staging, OS-locked publication, Home records, permissions and cancellation. Archives remain raw; decompressed hashes are not container checksums. Retries restart transfers. Stage 3 now launches supported installed formats; [the artwork follow-up](docs/home-artwork-and-deletion.md) adds chosen local artwork and confirmed game deletion with retained progress. Owner-server transfers, native Linux/Windows/Android execution, full offline activation and repair remain pending; the managed-save slice below adds progress synchronization. See [download evidence](docs/romm-downloads-and-input.md).

The 3DS add-on follow-up implements repair for its own tracked native title content; general base-game repair remains pending. A failed add-on import leaves the completed base installation available, with a visible error and manual retry.

Implement the selected 5.4.0 auth/account/capability contract, catalogue pagination/search/details and content download. Install shared ROM/game payloads transactionally, with progress/cancel/retry/receipts and committed Home entries. Add a second account and server early to prove private progress and correct ownership.

Acceptance: browse a real authorized catalogue; install a complete game; cancel or interrupt without exposing a playable partial entry; reuse shared payload for another eligible profile without sharing its saves/states. Network failures retain the installed library. Cover traversal/collisions, partial HTTP responses, integrity and disk-full errors.

## Stage 3 — Managed setup and one complete desktop game session

**2026-10-27 delivery follow-up:** bundled schema-2 recipes no longer depend on
`BROOMM_PROJECT_ROOT`. All twelve pinned macOS choices download reviewed HTTPS
archives. Dolphin's official 2609 DMG now reproduces all 2,667 files and nine
links through a fixed Dart signing recipe. An archived Ryubing 1.3.3 ZIP matches
all 16 tested files; only its empty root Finder icon marker is ignored. RetroArch
uses the published Broomm SDL3 frontend and all fifteen cores now download;
seven have newly validated official builds and eight retain their library hashes.
Normal setup requires no companion pack or import. First installs,
private archive extraction, checksum/inventory checks, bounded cancellation,
receipt publication and verified reuse work through the existing inline cards.
Version-1 local imports remain supported; capture tools and native gameplay
fixtures now explicitly use `tool/setup-development.json`.

The earlier delivery milestone passed its analyzer and **392 Flutter tests**.
Two full fresh native installs passed for its **12 choices and 14 additional cores**
with `project: null`. Current core-refresh checks are recorded separately in
[the public-core evidence](docs/retroarch-public-cores.json).
A subsequent GitHub Azahar stream disconnect retained four completed choices and
discarded the partial transfer; safe diagnostic regressions were added, and the
same fixture explicitly resumed to all 12 choices/14 cores with default-manifest
reuse passing. The source-replacement check then freshly downloaded Dolphin,
Ryubing and eight unchanged cores, installed all 14 additional cores, accepted
the earlier complete pack and verified restart/reuse after removing its private
source directory. It passed in 47 seconds with exact full inventories. Logs
preserve the original redacted failure. These checks verify
delivery and existing binary identities, rather than new gameplay/input or other
host acceptance. See [recipes, source evidence and limitations](docs/managed-setup-downloads.md)
and [machine-readable results](docs/managed-setup-downloads.json).

The fresh [macOS build](build/releases/Broomm-macOS-setup-fixes.zip) is
**20,346,293 bytes**, SHA-256
`1233d40d8883bb5c39b1cdb29c9417eb53692ae40cb619908861322f0ca39934`.
The application and three existing bridges contain ARM64/x86-64; ZIP integrity,
the bundled manifest hash and strict/deep signatures pass before and after fresh
extraction. This ad-hoc local development build uses the normal
`~/Library/Application Support/Broomm` folder, with self-updates disabled. The
[companion setup pack](build/releases/Broomm-setup-macOS-arm64.zip) is
**148,651,975 bytes**, SHA-256
`80712dce859de91ea7bf7c05b22931e1d734c81502c3d4ff87116e8388737654`.
It contains no firmware, keys, games, profile settings or progress. README.md
documents first setup, explicit effects, output folders and cleanup. No owner
data migration, OS dependency installation or GitHub publication was performed.

Implement the [setup JSON workflow](docs/emulator-support.md#setup-json-contract) in Dart. Generate the install/update plan and execute only when the user starts it. All configuration is Broomm-local, even for a selected system executable. No automatic updates or mutation of external installations.

Take one macOS/Linux combination from the selected roster through provisioning/resources, private configuration, controller assignment, app-wide single-game locking, process supervision and save/state manifests. The first slice is a sequencing choice within the full initial roster, not a reduction of scope. Expand one verified integration at a time.

Acceptance:

- Owner launches a game using the expected player port; a second launch from the same or another Broomm process is refused while it runs.
- Two profiles use the same ROM bytes but separate saves/states. External/default-user emulator settings and files remain untouched.
- A new setup file updates only the requested managed artifacts after user initiation; failure retains the prior installation and settings. Manual executable changes are detected without silently reverting them.
- Confirmed game exit, failed launch and cancellation all preserve local progress and correct session ownership. A wrapper exiting is not mistaken for the real writer stopping.

## Stage 4 — Offline recovery and cross-device progress

The first [cloud-save slice](docs/cloud-saves.md) implements acknowledged baseline B, local snapshot L and current managed remote R under the originating server/account. Only the exact `broomm`/`Broomm` save without a slot is an automatic target. Offline progress is checkpointed locally; R = B permits upload of L, divergent changes require a choice, equal contents acknowledge without another upload, and a remote-only descendant is restored before play. Commit ancestry detects competing Broomm writers after a last-writer-wins server race. This does not make RomM 5.4's upload endpoint an atomic compare-and-swap. Explicit source imports and independent named backups are available from Home Options. Native gameplay/cross-host and authenticated server acceptance below remain outstanding; unit/HTTP and isolated file round trips do not establish them.

Acceptance: save round trip between macOS/Linux devices in both directions; matched-build state round trip; incompatible state retention; offline progress with unchanged remote uploads automatically; remote progress from another device creates an explicit conflict. Cover lost upload acknowledgement, a remote write after comparison, revoked login, disk-full, damaged local recovery and switching away with a queued upload. Inactive servers/accounts remain paused until selected and never borrow the active account's token.

## Stage 5 — Tight desktop input and settings integration

The owner prioritized RetroArch, Dolphin, RPCS3, Azahar and Ryubing. The [first native experiment](docs/research/injection-validation.md) hooks each tested macOS build's own SDL dispatch table, observes real emulator calls, and exercises live routing/remapping using two in-process virtual controllers. No PGCS bridge or Go application code is imported. Continue with physical devices, Steam/Linux, reversed order, duplicate models and topology changes before treating assignment as production support. PCSX2/ARMSX2 and the remaining roster follow their own verified adapters.

Acceptance: real gameplay verifies player assignment for direct and Steam/Linux handoff, handheld plus external devices, and relevant X11/Wayland cases. Missing/incompatible bridges cannot falsely confirm assignment. PGCS's existing two-player bridge does not establish four-player support.

For the in-game menu, prefer C injection/interposition and supported runtime control paths over emulator changes/forks. Prove one renderer/host tuple, capture/neutralize input, and apply/read back one actual setting. Broomm records per-setting live versus restart-required behavior and warns only for the latter. A native UI fallback is useful where necessary but does not replace the unified-menu goal.

Acceptance: menu input never also controls gameplay; focus/fullscreen/renderer recreation and Steam overlay coexistence are checked; IPC failure has a recoverable route and preserves saves. Expand Metal/gamescope/other renderers with separate evidence. Android input injection and overlays are explicitly excluded.

## Stage 6 — Remaining roster and later host delivery

Complete the [initial emulator roster](docs/emulator-support.md), recording configuration isolation, game-save/state compatibility, input ports and restart semantics per supported macOS/Linux build. Add Windows native delivery with its own evidence.

Android uses detected installed emulator apps, or user-approved installation when absent, then the supported ROM/save/state launch/import contract. Verify content access, profile progress handoff, post-game reconciliation and a single session. Do not implement pre-launch controller assignment, native injection, overlays or desktop-style sandboxing. An app without usable save/state access needs an explicit capability limitation; do not invent compatibility.

## Later work

Computer games add native/Proton runners, user-initiated runtime provisioning, profile-specific writable prefixes and title save adapters. RetroAchievements remains deferred. Neither stage justifies speculative framework code during the emulator work.

## Verification and delivery

Update source provenance, decisions, acceptance evidence and walkthroughs with each change. Distinguish static checks, native automated execution and owner-performed gameplay/visual verification. No application test is claimed for the documentation baseline. Document checks cover local links/anchors, Markdown structure, source fingerprints and consistency with the owner's answers; external-link uptime is not exhaustively tested.

The documentation baseline and its source-reference links pass target/anchor and Markdown structure checks. The captured public JSON schema is parsed and fingerprinted. The native experiment builds through Devbox, its Dart tools pass formatting/analysis, and its five-emulator ROM suite records live input changes, pause/resume readback and native panel draw callbacks. This does not establish visual/fullscreen, physical-controller or Linux/Steam acceptance. No OS dependencies were installed and neither reference project's source/settings were modified.

The motion follow-up routes base SDL accelerometer/gyro sensors through the existing per-player ports. Dolphin, RPCS3 and Ryubing poll the routed sensors; Azahar receives sensor events through its scoped deferred watcher. Pairing cards show sensor availability, failed observations and live axes. Remote gyro pointing has an R3 recenter binding; Classic has no duplicate Remote motion. Capability and successful sampling remain distinct, so transient read failures neutralize data without removing the configuration needed for recovery. Native synthetic-motion checks passed in all four supplied motion-capable ROM fixtures; Dolphin also consumed both sensor types from the two connected physical Switch Pro controllers. This does not establish owner movement/pointing acceptance or Azahar final game HID readback. See [motion evidence and remaining scope](docs/research/controller-motion.md).

The latest control change uses L3+R1 for faces and L3+R2 for per-player gyro. Pairing changes remain pending until Apply; the playing-game chord is gated natively, then Dart pauses/applies/resumes after release. A disconnect or failed command prevents an automatic resume and returns to recoverable pairing. Acceleration remains active when gyro is disabled. Upright/Nunchuk pointer bindings select gyro when enabled/supported and relative right stick otherwise. Native Brawl testing exercises the actual Dart model and reads Dolphin raw cursor input across live off/on changes and a no-gyro source in the same process; final game IR camera output/physical feel remain owner checks. See the [current gyro evidence](docs/research/gyro-toggle.json).

## Managed setup and Home play — 2026-10-17

The Emulator Settings screen reviews version-1 setup JSON and explicitly installs the pinned local RetroArch/Snes9x, Dolphin, RPCS3, Azahar and Ryubing bundles into shared Broomm storage. It validates complete bundle inventories, internal links and hashes, stages privately, publishes receipts/selections, supports cancellation/retry and refuses manual/unrecognized replacements. Firmware/keys use explicit local resource slots. No archive downloader, arbitrary-version bridge support, system-executable picker or automatic updater is claimed.

Home and completed Store downloads offer Play for SNES, GameCube, Wii, PS3, 3DS and Switch. Entry files come from the owned download receipt rather than fixture titles. The session freezes the selected profile, acquires the same coordinator/native writer locks as setup, creates private emulator data, waits for actual native readiness, then shows the redesigned console pairing UI. Existing join/test/layout/motion/overlay/disconnection behavior is retained. Normal exit and failures return to Home after writer observation; profile changes are unavailable while playing. Local progress persists; the subsequent managed-save slice adds scoped RomM synchronization and explicit import/backup actions.

The implemented tested package set is macOS arm64. Linux/Steam/gamescope, Windows, Android handoff, other roster members and physical gameplay acceptance remain open. The overlay remains the existing external macOS Flutter window. See [the detailed record](docs/managed-emulators-and-play.md) for exact builds, commands, failure investigations and verification scope. Earlier milestone counts above are historical.

## Remembered sign-ins and platform settings — 2026-10-17

The explicit focus order described in this historical milestone now applies to Tab. The owner's subsequent scrolling/navigation report led to spatial arrows/controller traversal, whole-card/field reveal, true scroll-edge selection and cancellation of obsolete scroll animations. See the [corrections and their separate verification](docs/navigation-and-motion.md#scroll-and-direction-corrections-after-owner-testing).

Public Argosy source confirms saved per-account bearer-token restoration. Broomm now stores reusable refresh/client credentials through direct OS secure-store adapters, verifies server/account correspondence and protects refresh/publication with a stable cross-process profile lock. Switch profile retains authentication; explicit device sign-out deletes and verifies the stored credential while keeping profile metadata and progress. A storage failure preserves the current successful session and produces a visible warning. Missing/rejected and unknown/locked/offline cases remain distinct. No password or OAuth access token is persisted, no new dependency was added and no reference-project code was copied. New device-approval/QR login remains unimplemented.

Text-field navigation requires Enter to edit; Escape ends editing while retaining field focus. Pointer/touch still edits immediately, and controller activation opens the virtual keyboard. Emulator Settings lists all server platforms, shows unsupported-system messages, resolves a per-server/platform default for Play, expands setup review within its card and follows explicit focus order through expanded actions. Configured emulators offer confirmed shared removal, with retained profile settings/saves/states and ROMs. Durable pending-removal checkpoints allow cleanup to finish after interruption; the same session lease excludes live games.

Analysis and 115 Flutter tests pass, including actual card-driven fixture install/remove, held cross-process locks and malformed-default preservation. The macOS app builds; three native Keychain/window tests, separate-process Keychain restore and real SNES Home Play pass. Phone/desktop widget PNGs were inspected. Linux/Windows/Android credential adapters have source inspection only; no native builds/runtime, live owner-server sign-in or physical Steam/controller acceptance is claimed. Linux needs an existing unlocked Secret Service provider; Windows enforces the native credential blob limit. See [tradeoffs, commands, exact evidence and remaining scope](docs/remembered-signins-and-platform-settings.md).

## Home artwork and local game deletion — 2026-10-19

Mapped RomM downloads now offer sequential square-PNG and hero pickers using the mapped SGDB ID and a separate secure per-profile API key. Galleries are paged and bounded; closing a page cancels only its requests. Selection verifies image dimensions/decoding and publishes immutable local files plus an atomic record. Home uses the square tile and a top-aligned, aspect-preserving hero over 75% of its height, fading into the unchanged atmosphere. Missing/failed/skipped art retains the existing fallback and completed game. Select Artwork refreshes the RomM mapping and repeats the same flow.

Home Select opens Select Artwork/Delete, with right-click, long-press, Options and keyboard equivalents. Modal return retains the hovered title. Confirmed deletion removes only shared local game/artwork, preserving all saves/states, other games, emulator data and remote content. An external durable deletion intent survives loss of the cleanup folder's inner receipt, supports pre-rename/partial/marker-only retry and blocks play/reinstall until finished. Session and library leases exclude active writers and concurrent mutations.

Analysis and 149 Flutter tests pass; four native macOS tests pass, including independent SGDB/RomM Keychain slots. Decoded artwork is checked in inspected desktop/compact widget PNGs; real RetroArch Home Play with the supplied SNES ROM passes. The release-mode app and extracted ZIP pass signature/integrity verification. No new dependency or emulator bridge change was introduced. Live authenticated SGDB, physical input, other-host native verification and standalone/notarized distribution remain separate. See [behavior, commands, tradeoffs and exact evidence](docs/home-artwork-and-deletion.md).

## Grouped catalogue and Home refresh — 2026-10-19

Store requests use RomM 5.4's metadata grouping and retain its server totals/offsets, filters and visibility. Sibling ROM identities and tagged filenames drive a refreshed version chooser before download; single-version downloads stay direct. Cancellation, permission failure, mismatched identity and a late result after profile switching cannot select another payload. SteamGridDB artwork adds an optional third logo picker, PNG/WebP validation and atomic logo persistence alongside retained icon/hero choices. Home displays the logo with a typed-title fallback, larger icons without captions, adjacent actions and bottom-right profile/tagline controls. Timed top-left cards replace persistent notice strips and the artwork Snackbar without shifting content or taking focus.

The resize regression exposed underlying details autofocus stealing the version modal's selection. Route-aware autofocus now preserves the chooser through desktop/compact resizing; footer navigation and gameplay-return feedback also have observable widget checks. Analysis and 155 tests pass, with twelve inspected offscreen PNGs and a real supplied-SNES Home Play check. Exact sources, final commands, macOS release/archive integrity and remaining native/live-service limits are recorded in [the follow-up](docs/catalogue-and-home-refresh.md). No dependency, native adapter, emulator bridge or save/sync workflow changed.

## 3DS updates and DLC — 2026-10-22

3DS downloads automatically discover and install decrypted CIA updates/DLC. Home Select adds **Download Updates and DLC**, which refreshes the authorized manifest, reuses verified existing CIA files, downloads changed packages without the base ROM and reconciles private Azahar content. Publication uses shared immutable sources/payloads and per-profile ownership/recovery journals. Repeated checks repair tracked deployed content from the verified cache; untracked files are preserved. Game deletion removes owned content/tickets across profiles and retains all progress and content still claimed by another installed ROM. Home blocks launch while that game is installing; artwork selection follows completion.

Analysis and **175 Flutter tests** pass. The supplied real Smash Bros. DLC passed import through managed **Azahar 2126.1.2**, repeat checking without transfer/import, second-profile application and all-profile uninstall with three retained progress sentinels, using isolated APFS copies. Final measured phases were 3.193 s initial import/deployment, 1.220 s repeat, 1.509 s second profile and 0.433 s removal. The macOS release app and extracted ZIP pass strict/deep signature and archive integrity verification. No new dependency or native bridge change was introduced. Live authenticated transfer, in-game DLC visibility, a real update CIA and non-macOS native verification remain separate checks. See [contracts, walkthrough and limitations](docs/3ds-updates-and-dlc.md) and [source/build evidence](docs/3ds-updates-and-dlc.json).


## RetroArch, Wii/Switch packages and firmware — 2026-10-23

The setup/resolver now installs and selects pinned core binaries for all 18 additional RA-based platforms in the server inventory. Profile/game/core-specific save directories, ZIP inner-member identities, native SRAM/RTC/VMU exports, exact core state groups and platform testers extend the existing session/cloud workflow. The SNES boundary remains separate. A native shutdown correction leaves RetroArch's save flush to its QUIT path, with sampling stopped first and quit confirmation disabled.

Wii and Switch now reconcile attached update/DLC sources, stage real native imports/scans, publish private owned content with recovery journals, and uninstall across profiles while retaining progress and shared references. WiiWare base WADs, tickets, shared NAND contents and DLC progress have explicit boundaries; system WADs are excluded. Switch missing resources use the owner's one-ZIP-plus-two-exact-key-filenames layout from the RomM firmware catalogue, with bounded extraction/checksums and no replacement of configured resources. Setup/launch and package phases remain visible. No arbitrary custom-emulator import or built-in PS4 emulator is claimed.

Native checks include all 14 core ABIs, 13 new game/pairing/pause/remap/state routes, six real ordinary-save export/import round trips, both real WiiWare/DLC fixtures, the real Pokémon Quest update and five DLC packages, fresh automatic Switch firmware/native game initialization, existing SNES launch and native writer/RPCS3 installer regressions. The supplied media and all fixture progress stay in isolated test roots; no remote save was changed. The final test/build/archive counts, hashes and artifacts are in [the machine-readable record](docs/retroarch-wii-switch.json). Five new optical/BIOS routes, in-game DLC recognition, full special peripherals, physical/cross-device and non-macOS acceptance remain outstanding.

## RetroArch save verification after owner testing — 2026-10-23

Owner reports now distinguish verified launch/state/cloud observations from failed ordinary progress. Opera's raw NVRAM export and upload readback now share a concrete native filename/version boundary. Flycast sessions force all VMUs into private per-game storage using the pinned build's real option name and override precedence; native disc-ID card names and observed state filenames are retained. Sole-game legacy cards migrate with a durable ownership record while originals remain intact; ambiguous histories and differing private data are preserved. Compressed cartridge saves now follow the frontend's observed outer-ZIP basename. Retained retries accept actual core IDs containing underscores and retain raw-save identity after a native installation is removed.

Save-capable native fixtures cover the ordinary file/sync boundaries; the 32X EEPROM sentinel is distinguished from game-created progress. NES 1943 correctly creates no ordinary save or empty upload. Stella and Beetle Lynx do not expose ordinary cartridge save RAM in the pinned builds; state transfer is checked instead. Saturn still lacks regional BIOS in RomM, and Jaguar CD native validation is deferred by the owner. The [updated matrix](docs/platform-support-matrix.md), [walkthrough](docs/retroarch-save-followup.md) and [evidence record](docs/retroarch-save-followup.json) report exact results, failures, counts and delivery. Native tests use disposable profiles and a fixture server; owner progress and remote saves are unchanged. Cross-device and other-host acceptance remains separate.

## PlayStation and PlayStation 2 — 2026-10-23

The managed pack adds DuckStation 0.1-12083-g00e299795 ARM64, ARMSX2 nightly-20261023 ARM64 and PCSX2 2.8.2 x86-64 through pre-existing Rosetta on the Apple Silicon host. Home resolves PS1/PS2 media into the same loading/pairing/session flow. New DualShock/DualShock 2 testers use the existing join, face-swap, paused menu and disconnect behavior. The independent C bridge uses each pinned emulator's own SDL3, queued native pause methods and real state acknowledgment. No emulator implementation is copied, no source patches or dependencies are added, and no system settings are changed.

Profile/game-private native whole cards participate in BROOMM timestamped save versions, explicit import/backup and existing recovery/conflict handling. Both PS2 choices share ordinary `.ps2` cards and BIOS, with separate native configuration and exact-build states. DuckStation uses `.mcd`. Multi-card native ZIPs preserve both slots; unsupported individual-game/container formats are rejected. Missing BIOS files come from the same RomM platform with checksum/format checks, visible phases and reuse. Native `-datapath` suffixes and DuckStation's private HOME are measured, rather than inferred from general Qt conventions. Rendering preferences remain intact.

Analysis and **299 Flutter tests** pass. The three-emulator native suite passes using Crash Bash and Harvest Moon: Save the Homeland: managed installation, real BIOS bytes, input readiness, joining, pause/live remap, same-process disconnect/reassignment, normal shutdown, native cards, cloud fixture upload/readback/export/restore and matching native states. Both PS2 builds also execute native state loads. DuckStation creates a native 128 KiB card; the tested PS2 cards are native blank 8 MiB cards with ECC. No completed in-game save-point or physical-controller acceptance is claimed. Both Sony console sockets currently retain their configured pad type, with unassigned input neutral; dynamic emulated unplugging remains a gap. The separate Flutter menu surface and missing non-macOS native packages remain explicit.

The existing six-game native regression also passes after the shared bridge changes. The macOS release and freshly extracted ZIP pass archive integrity and strict/deep signature checks. The [integration walkthrough](docs/playstation-support.md), [machine-readable evidence](docs/playstation-support.json) and [updated support matrix](docs/platform-support-matrix.md) retain exact builds, hashes, diagnostic failures, test scope and the new macOS release output. Saturn's earlier BIOS/native-progress prerequisite was subsequently verified in [its separate record](docs/saturn-verification.md). PS4 remains an ordinary downloadable platform without a built-in emulator. PSP was the remaining launch route at this milestone and is implemented in the following section.

## PSP and additional Switch emulator — 2026-10-23

The macOS ARM64 pack now includes official PPSSPP 1.20.4 and Eden 0.2.1. Eden is an independent Switch card/default choice after Ryubing; the upstream macOS distribution is experimental. Both use verified private configuration, the existing managed installer/no-game settings entry, native controller/pause/live-remap/disconnect interfaces and session supervision. PSP adds a single-controller handheld tester and verified ISO/CSO/PBP metadata; it needs no BIOS. Its native game-created savedata ZIPs and revision/build-compatible states participate in BROOMM history, explicit import/backup and existing conflict/recovery. Native destination/ZIP DLC installation tracks individual files and preserves new saves on uninstall; generic PSP patch execution is not claimed.

Eden uses independent console accounts, native save-directory boundaries, firmware/key paths and NAND add-on ownership. Logical ordinary Switch cloud exports remain compatible with Ryubing without copying identities or native indexes. The known installed update/DLC selection is prepared when the default changes. NSP title association and encrypted native content-ID readback are performed in Dart using the existing Apple AES primitive through FFI. Eden currently accepts one update NSP plus multiple DLC packages; ambiguous update versions are retained with an actionable error. No new runtime dependency, emulator implementation source or OS installation is introduced.

Analysis and **313 Flutter tests** pass. Native PPSSPP checks pass on N+ and Puzzle Bobble Pocket: actual core-button readback, paused live remap, disconnect/reassignment, game-created ordinary saves, state creation/loading and fixture cloud readback/export/restore. The frontend's final boot transition is verified before pairing to prevent an early native pause from being overwritten. Eden checks pass on Pokémon Quest: actual program/Npad/two-port state, paused remap, disconnect and a seeded native save-directory/cloud round trip. Six real update/DLC NSPs generate 14 validated NCAs, deploy across two profiles, repeat without transfers, uninstall with progress retained and load the update in native Eden. In-game DLC acceptance, game-created Eden saves, longer gameplay, physical input and non-macOS delivery remain separate.

The six existing native fixtures and the three-emulator Sony suite pass after the shared SDL additions. All twelve private no-game applications start and exclude competing sessions; five native writer/installer guard cases pass independently. Apple C static analysis reports no diagnostics, and the scoped PSP preference fixture passes AddressSanitizer/UndefinedBehaviorSanitizer. The final PSP fixture distinguishes actual ordinary saves from state-only BROOMM bundles; updated Quest closes normally, while an observed unpatched native guest/shutdown fault remains an experimental Eden limitation. No owner process was terminated or owner/remote progress changed.

The new macOS release ZIP is `build/releases/Broomm-macOS-arm64-psp-eden.zip` (20,001,329 bytes). Archive integrity, source/fresh-extraction strict/deep signatures and bundled setup/bridge fingerprints pass. Source/output hashes, retained failures, commands and limits are in [the evidence record](docs/psp-and-eden-support.json). The [walkthrough](docs/psp-and-eden-support.md) and [colored matrix](docs/platform-support-matrix.md) supersede older PSP-pending descriptions. The separate Flutter overlay surface and Linux/Steam/gamescope acceptance remain outstanding.

## Android external emulator audit — 2026-10-26

Android previously had sign-in and launcher input but reached desktop-only emulator setup/launch. It now has separate installed-package discovery, platform cards/defaults, official installation links, a checked APK/system-installer action and no-game app opening. Home uses concrete exported Android activities and confined read-only ROM URI grants, bypassing desktop controller pairing/injection/overlays. Discovery failures retain observations; opening an installer is followed by package readback rather than being called installation success.

PPSSPP, melonDS and Azahar have profile-specific Broomm DocumentsProvider roots and explicit in-emulator folder setup. Existing BROOMM workflows use those native files: PSP savedata/Android-build states, DS raw `.sav` and Azahar data/extdata/states. APK byte fingerprints prevent trusting a different emulator build's states. PSP native-folder/ZIP DLC and owned cleanup reuse the Dart installer. No existing external data is adopted or swept. Android sessions keep the production lease and a durable recovery marker until explicit emulator-closure confirmation; open writable descriptors block finalization. Return/resume alone is not writer-exit evidence. Interrupted/changed-build progress stays available for review.

**Android parity remains incomplete.** RetroArch, Dolphin, DuckStation, ARMSX2 and Eden still need Android save/storage adapters; DS states are missing. Android core/BIOS setup, CIA/WAD/NSP installation, Switch firmware/keys and associated external-content removal are not implemented. Their desktop installers are never called on Android. Store/download behavior remains ordinary, including PS4, but those native features are not advertised as working. Initial connected-folder sync runs before launch; background work only retries sealed progress while no Android session is pending.

Analysis is clean and **328 Flutter tests** pass, including 15 new Android boundary/workflow checks. All six Android Kotlin sources compile with the pinned Devbox Kotlin/JVM toolchain and hash-pinned Android/Flutter compile APIs. Compilation is not an APK build or runtime evidence: this host has no full Android SDK/device, and no Android emulator installation, SAF folder selection, gameplay, real save/state load or physical input was executed. No runtime plugin, emulator code or OS dependency was added. The main Flutter environment is unchanged; a separate development environment avoids the macOS license-name collision in Nix profiles. See [Android status, remaining work and sources](docs/android-emulators.md), [evidence](docs/android-emulators.json) and the README walkthrough. Native device acceptance and all red Android matrix cells remain open.

## GitHub release preparation — 2026-10-26

The owner selected Teddy's release workflow/version policy. `.github/workflows/release.yml` now defines PR checks and five package targets: macOS universal, Windows x64, Linux x64/ARM64 and Android universal. `version.txt` starts at `0.1`; the existing tag ledger automatically supplies stable patches on main and candidates on develop, without version-only source commits. Dart tooling implements planning/ownership validation, complete package/checksum/commit records and draft-first publication with upload readback. PRs do not publish or receive signing secrets; completed public releases are immutable on rerun. Both publishing branches share the queued release train.

CI uses the existing Flutter pin, locked project Linux/Android/lint Devbox environments and pre-provisioned native SDKs. Windows uses a workspace-local Flutter SDK matching the Devbox pin because Devbox has no native Windows backend. Linux uses Devbox headers/tools with the pre-provisioned Ubuntu compiler ABI, then rejects missing host dependencies and Nix runtime paths. Android uses copied private SDK components and a persistent four-secret release keystore; Gradle explicitly applies Kotlin with built-in Kotlin disabled, reads optional signing properties and pins the reviewed build tools/NDK. No OS package install, global SDK selection, new Flutter runtime plugin or emulator download is introduced. Developer Mac builds retain their old checkout behavior; `--portable` removes that checkout define from release builds.

Static analysis is clean and the complete suite passes **337 Flutter tests**, including nine release regressions. All **six macOS native host tests** pass with zero skips/failures; two existing XCTest deployment-target link warnings remain recorded. The release packaging path builds a universal app and all three universal C libraries, verifies architectures/deep signatures, then writes the ZIP/checksum/JSON. Fresh extraction also passes strict/deep signature verification and reports native version `0.1.0` / build `1001`. The local development artifact is `dist/Broomm-0.1.0-pr1.1-macos-universal.zip`, **20,010,754 bytes**, SHA-256 `ae66e5963a9856083732fa2f84b79b0916ef54f9ae362a47935f8faa2d72aa8a`. It was built from the cumulative uncommitted tree against base `4c28719`, not from a published revision.

Full Dart formatting now passes after correcting two existing test-file formatting differences. Workflow/ShellCheck validation uses a narrow, documented actionlint 1.7.12 workaround for GitHub's newer `concurrency.queue` field; the queue/cancellation values are checked independently. A real clean temporary Git checkout also exercises the version CLI without package caches. Diagnostic logs retain the sandbox socket/Nix-cache constraints and corrected validator/format findings. The root Devbox manifest/lock and pubspec lock remain unchanged.

Bash files retain LF on Windows checkouts. The tracked bootstrap Flutter crash report is removed from the current source tree after preserving an identical ignored copy; existing Git history is unchanged. New signing files, crash reports and release outputs are ignored.

**Initial local-only evidence:** the preparation above preceded the first GitHub run and did not establish hosted/native Linux, Windows or Android results. The [release walkthrough](docs/github-releases.md) explains exact branch/version behavior, prerequisites, outputs, external effects, cleanup and existing emulator acceptance limits. The platform matrix is unchanged by CI build coverage.

### First hosted CI corrections — 2026-10-26

The owner supplied six failing jobs at `b3fddece07a1198d44522c8841f5ed80482dd3b1` and confirmed a successful Android build/signing setup. Corrections address Windows native-path handling in add-on inventories and artwork cleanup, portable file copy/checksum operations, macOS-specific presentation fixtures, Windows PS2 fixture positioning and download teardown before releasing temporary storage. The native writer test builds its own private guard. The macOS frame test now chooses a screen-fitting frame with exact assertions and improved failure diagnostics; the supplied hosted log omitted its underlying assertion, so the runner-specific cause remains subject to rerun. Linux GTK/pkg-config use a coherent glibc 2.39 Nix snapshot and fail early with complete dependency/linker diagnostics.

Local validation passes **342 Flutter tests**, clean analysis, **216** formatted Dart files, workflow/ShellCheck and **six native macOS tests** after rebuilding the host and native libraries. Nix evaluation verifies distinct x64/ARM64 Linux target dependencies (GTK 3.24.43, GLib 2.80.4, glibc 2.39); it is not a Linux compile/run. Two existing XCTest SDK link warnings remain. No tests were skipped, assertion failures suppressed or timeouts increased. New Windows/Linux native verification and a complete hosted matrix remain pending. No commit, push, tag or release was made by this follow-up. See [failure details and reproduction](docs/github-releases.md#first-hosted-failures-and-corrections--2026-10-26) and [fingerprints](docs/github-ci-followup.json).

### Second hosted CI corrections — 2026-10-26

Four new logs at `208dda7dc6e3d80f697377cd01b069f48a6405b7` expose ten remaining Windows tests and a Linux Devbox bootstrap syntax error. The bare GTK flake plus output list generated an empty `gtk3.` selector; explicit `#gtk3^out,dev` now passes actual Devbox environment generation and pkg-config execution on macOS with GTK 3.24.43 and GLib/GIO 2.80.4. This corrects the previous validation gap: package metadata evaluation alone did not exercise Devbox's generated expression. No cache deletion is required by the reproduced cause.

Windows fixes compare RPCS3 profile directories as native URIs, retain Switch NSPs referenced from native metadata regardless of separators, and recognize firmware NCAs by leaf name. Ownership checks, foreign data preservation and incomplete-resource protection remain enforced. Six added regressions cover forged/wrong-account RPCS3 profiles, retained/extraneous Switch package references and both engines' incomplete firmware trees. All **348 Flutter tests**, static analysis, **216**-file format check and workflow/ShellCheck pass locally; the portable macOS debug app is rebuilt. Native Windows execution and Linux compilation still require a new hosted run. No tests are skipped and no timeouts are enlarged. This follow-up makes no commit, push, tag, release or signing change. See [details/reproduction](docs/github-releases.md#second-hosted-ci-corrections--2026-10-26) and [fingerprints](docs/github-ci-second-followup.json).

### Third hosted CI corrections — 2026-10-26

Three new logs at `cf27b39bef293bef31908e422280f1d9ad6d485c` show three remaining Windows Switch package failures and Linux x64/ARM64 linker failures. Native Switch indexes normalized path separators while publication still used raw string keys, leaving references to a renamed staging directory. Publication and retention now share file-URI identity and write native destination paths. Two additional regressions cover both indexes with mixed Windows separators, UNC paths/encoded characters and unrelated metadata; the existing package ownership/removal cases stay enabled.

The Linux link lines mix newer Pango 1.57.1 from Flutter's Nix wrapper with the selected Pango 1.52.2/GTK stack. CMake and compiler shims now restore the captured Devbox target pkg-config graph and clear competing flags/search paths after that wrapper runs. The manifest/lock expose the existing GTK graph's private development metadata from the same snapshot and preflight both dynamic/static queries. Both actual Linux target metadata graphs resolve on macOS using the host pkg-config tool; this is not Linux compilation. A native macOS GTK/GLib/GIO linkage probe exercises the production CMake boundary under poisoned inherited flags, literal paths/arguments and missing SDK selection.

All **350 Flutter tests**, clean analysis, **217**-file formatting, workflow/ShellCheck and the portable macOS debug rebuild pass. Windows execution, native Linux compiler-shim execution, full Linux builds/runtime auditing and a complete hosted matrix remain pending. The unchanged six native macOS app tests are not recounted as a new run. No test is skipped, assertion relaxed, timeout enlarged, signing secret changed or OS dependency installed. No Git commit/push/tag/release or owner-data mutation is performed. See [details/reproduction](docs/github-releases.md#third-hosted-ci-corrections--2026-10-26) and [fingerprints](docs/github-ci-third-followup.json).

### Fourth hosted CI follow-up — 2026-10-26

The logs at `988353f26a3e21f69f4ed73e66aa5987826f1cf9` have one Windows failure: the full-size PS2 engine-switching save test times out at 30 seconds, then fixture cleanup collides with a live save worker. The previous Switch failures are absent. Linux's static preflight now exposes a missing `xtst.pc` through AT-SPI. The previous closure-wide metadata query found directories Devbox did not propagate. Following only declared outputs and propagated build inputs reproduces the failure for both architectures; exposing the existing pinned XTest primary output makes both full dependency queries pass.

CI runs the two full-size card tests in a separate single-suite step on every checks host, including after an earlier check failure unless canceled. Test assertions, card sizes, checksum/readback behavior and 30-second limits stay intact. Failure-only phase timings identify the pending operation. Complete test workflows drain before temporary storage cleanup, and undrained workers retain their fixture directory. A deliberate 500 ms timeout in a private copy stays a failing test while its roughly eight-second workflow finishes before cleanup, without a secondary deletion failure. Windows resource contention remains a hypothesis; the scheduling change needs hosted verification.

Local **348 + 2 = 350 tests**, clean analysis, **217**-file formatting, workflow/ShellCheck and both restricted Linux metadata queries pass. Native Windows execution, Linux builds/runtime checks and the complete hosted matrix remain pending. Product/native sources are unchanged; no new app build or native app-test run is claimed. No test is skipped, assertion relaxed, timeout enlarged, OS dependency installed, signing changed or owner-data/Git publication effect performed. See [commands and limits](docs/github-releases.md#fourth-hosted-ci-follow-up--2026-10-26) and [fingerprints](docs/github-ci-fourth-followup.json).

### Fifth hosted Linux build correction — 2026-10-26

Both Linux logs at `4c366be55013f35dc243ddd6da9e8226ce8741be` pass dependency queries and Flutter assembly, then fail compiling `my_application.cc` because GTK's shared compiler flags omit X11's private headers. X11 is already in the SDK. The root CMake project now imports `x11`, the runner consumes `PkgConfig::X11`, and both preflight queries include it. No dependency manifest/lock change or window/backend behavior change is needed.

GTK-only flags reproduce the exact header failure against the real runner for both Linux architectures. A private object-only CMake harness uses the actual dependency/settings declarations and runner target; all three source objects compile for x64 and ARM64 with `-Wall -Werror`. ELF checks verify all six architectures, both X11 branches and the explicit libX11 link inputs. Full shared/static metadata queries and workflow/ShellCheck pass. The harness uses approved Apple Clang 21.0.0 with pinned Linux/Flutter/C++ headers and supplies compiler-work/ABI cache values only for the object-only cross check; production native compiler/link checks are unchanged.

This is cross-compilation on macOS, not Linux execution, final application linking, bundle auditing or gameplay. Those native checks and the complete hosted matrix remain pending; the new logs supply no Windows result. The unchanged Flutter suite and native macOS app tests are not recounted as new runs. No OS dependency installation, owner-data effect, test skip/timeout relaxation, signing change or Git publication is performed. See [reproduction and limits](docs/github-releases.md#fifth-hosted-linux-build-correction--2026-10-26) and [source/object evidence](docs/github-ci-fifth-followup.json).

### Sixth hosted CI follow-up — 2026-10-26

At `087aaa1889f1c9fb46e7a04fcaee070054aa8ccf`, the supplied macOS native test command succeeds; the job fails uploading its results because GitHub's artifact-storage hostname cannot resolve. This requires a job rerun, not a native test correction. The ARM64 log now confirms successful compilation/linking/bundle installation before the audit rejects Nix-resolved libepoxy. The script was checking the launcher before removing the engine's own SDK RUNPATH. Both exact locked Linux engines contain those paths.

Bundle preparation now finishes for every ELF before any dependency tree is checked. SDK paths/interpreters, missing libraries and loader errors remain failures, with per-binary diagnostics. Three native regression cases are added to both Linux build jobs: forced traversal orders with relocation/execution, missing transitive dependencies and an SDK interpreter. All fixtures stay private and clean up on exit.

Workflow/ShellCheck and shell syntax checks pass locally. Actual pinned x64/ARM64 ELF copies reproduce the old ordering failure and pass the corrected preparation/order checks through a modeled loader boundary on macOS; loader-error and SDK-interpreter failures remain visible. Source engine hashes remain unchanged. This is metadata/patch verification, not Linux execution: the new native tests, host `ldd` resolution and a complete hosted matrix await CI. Unchanged Flutter/native macOS application tests are not rerun or claimed anew. No tests are skipped, limits relaxed, OS dependencies installed, signing changed, owner data touched or Git publication performed. See [walkthrough and limits](docs/github-releases.md#sixth-hosted-ci-follow-up--2026-10-26) and [fingerprints](docs/github-ci-sixth-followup.json).

## Application updates from GitHub — 2026-10-26

The owner selected Teddy's updater as the reference. Official release builds check the public Broomm repository at startup and every six hours, with manual checks and stable/candidate channel selection in Settings. A newer complete release adds **Update Broomm** first on Home without changing the selected game's identity. Activating it starts a controller/keyboard-navigable download, checksum/build-record validation, private preparation and desktop replacement/restart. Development and PR builds stay manual. Release packaging embeds the full version/target and an installation inventory; emulator updates remain user-initiated setup imports.

The Dart workflows use existing HTTP, digest and confined archive mechanics without new runtime dependencies. OS adapters perform only exclusive directory moves/relaunch or Android package inspection/installer handoff. The updater finishes save work, checkpoints the game download queue and obtains the session lease before exit. Failed checkpointing retains the queue and its ownership for retry. Cancellation is fenced before OS handoff, a rejected exit disarms the helper, and replacement/launch failures preserve recovery evidence and attempt to restore the old bundle. Games, emulator configuration, accounts and progress remain outside the replaced installation. Android requires OS permission/confirmation and controls the final Open action; silent installation or guaranteed automatic Android relaunch is not claimed.

Local validation passes **371 ordinary + 2 full-size = 373 Flutter tests**, clean analysis, **228**-file formatting, workflow/ShellCheck and generated-helper shell checks. All **six native macOS host tests** pass with zero failures/skips; the two existing XCTest deployment-target link warnings remain. The portable macOS debug app builds, and all **seven Android Kotlin sources** compile with the pinned toolchain; the compatibility fallback emits two API deprecation warnings. Native macOS fixtures verify exclusive moves against occupied destinations and actual Launch Services replacement/relaunch, alongside independent-process locks, rollback, cancellation, queue persistence and controller navigation. A real public `v0.1.0` package (20,018,724 bytes) passes GitHub selection, checksum/build-record validation, private extraction and strict/deep signature checks without installing it or touching owner progress.

The first published release containing this code is needed before later releases can be discovered automatically; the existing public `v0.1.0` predates the updater. A real owner upgrade between two updater-enabled releases, Windows/Linux native replacement/relaunch (including gamescope), and Android device installation remain acceptance work. Native-host-specific regressions remain enabled on their corresponding CI runners. Test-fixture scheduling/teardown findings and the corrected intentional-future lint are retained in ignored diagnostics; no assertion or timeout was relaxed to obtain a pass. No OS dependency/global SDK change, signing change, commit, push, tag or release is performed. See the [walkthrough and recovery notes](docs/application-updates.md), [verification record](docs/application-updates.json) and README actions.

The requested current macOS delivery is [Broomm-macOS-application-updates.zip](build/releases/Broomm-macOS-application-updates.zip), **20,097,507 bytes**, SHA-256 `49908b5efa83ebc5499247338c78ac4763b66ded1b851a59f0b0804e69f31a05`. A fresh release-mode build and all three native bridges contain ARM64 and x86-64. ZIP integrity and source/fresh-extraction strict/deep code signatures pass. This ad-hoc-signed development package uses the checkout's existing data/setup paths, retains an explicit `0.1.0-dev` identity and contains no emulator, BIOS, ROM or progress payload. Automatic installation remains enabled only in official release builds. AGENTS.md now records the owner's standing requirement to include the current macOS build link in deliveries. Application sources are unchanged by this packaging follow-up; the preceding test results are retained rather than claimed as new runs.

## Infinity application icon — 2026-10-27

The owner selected the existing mint infinity mark for Broomm's application icon.
The pinned Flutter renderer now produces a 1024 px master, transparent mark,
seven macOS catalog sizes, nine Windows ICO sizes, a Linux window/theme PNG and
five Android legacy/foreground densities. Android 8+ adaptive and Android 13+
themed resources share the mark; generation checks every visible foreground
pixel against the 66 dp circular safe zone. These are checked-in native resources
used by every build mode, with no new renderer/plugin/runtime dependency. The
existing Material Icons glyph's license is retained and bundled on every target.

Linux loads the window icon relative to its executable rather than launch cwd.
Its bundle also carries standard hicolor/desktop-entry assets; no host desktop
registration or theme/cache changes are performed. Analysis is clean and all
229 Dart files pass formatting. The existing object-only cross-check compiles
all three actual Linux runner sources for x64 and ARM64 with `-Wall -Werror`.
This is not native Linux execution or linking. The renderer completes with the
expected PNG/ICO formats and density sizes; the first attempt retained the Nix
license copy's read-only mode, corrected only on the project-owned copy before
regeneration. No assertion, test or timeout is relaxed.

The fresh [macOS build](build/releases/Broomm-macOS-infinity-icon.zip) is
**20,306,518 bytes**, SHA-256
`ae598ba5e3fa67f96381a35ec5864a00a5e8c59031d45dd112e5af04b5d8c13b`.
The application and three bridges contain ARM64 and x86-64; ZIP integrity and
strict/deep signatures pass before and after fresh extraction. The packaged
ICNS and CoreUI catalog retain their hashes, both native icon metadata keys
name AppIcon, and the compiled catalog includes every source size. The extracted
256 px ICNS image was visually inspected through the image-view tool; no
computer-control tools or owner app/progress data were used. This remains an
ad-hoc-signed local development build using this checkout's existing data paths,
without emulator/BIOS/ROM payload or enabled development self-updates.

Native Windows resource compilation, Android APK/launcher rendering and Linux
desktop/Wayland icon lookup remain host acceptance checks. The earlier Flutter
and macOS host suites are not recounted as new runs for this artwork change.
The [artwork walkthrough](assets/branding/README.md) documents regeneration,
licensing, outputs and cleanup; [the verification record](docs/application-icons.json)
retains source/asset fingerprints, exact commands, diagnostics and platform limits.
No OS dependency, global SDK, emulator configuration, signing identity or Git
publication is changed.


## Standalone RetroArch desktop release pipeline — 2026-10-27

The owner-selected sibling `broomm-retroarch` now contains an independent native
GitHub Actions build/release workflow for macOS ARM64/Intel, Linux x64/ARM64 and
Windows x64. Android is explicitly excluded. Exact RetroArch 1.22.2/SDL 3.4.0
source pins, shared SDL3/OpenGL Core/Slang/network control configuration, private
toolchains, notices, native probes, per-file inventories/checksums and complete
corresponding sources are implemented. The queued release train uses
`version.txt` plus automatic stable/candidate tags; only a complete checked
artifact set can be published through a draft. Existing tags/releases are
preserved, and failed GitHub access is never treated as confirmed absence.

On macOS 27.0.1/Apple Silicon, 17 packaging/release regressions and workflow/
ShellCheck pass. A native frontend build passes SDL virtual-gamepad input,
feature/architecture/minimum-OS/relocation/signature checks, actual playing/
paused network command readback and clean QUIT. All 29 files, permissions,
signatures and standalone feature startup pass after fresh ZIP extraction.
Pinned Linux SDK metadata is verified for both architectures; native Windows,
Linux and macOS Intel execution, the first hosted release and Broomm physical
controller/gameplay adoption remain pending.

No project commit, push, GitHub release, Flutter change or trusted setup-hash
replacement was performed. The current Broomm macOS application stays unchanged;
a separate 8,119,704-byte ARM64 RetroArch ZIP is available. See
[distribution status, artifacts and adoption steps](docs/retroarch-distribution.md)
and the sibling project's README/IMPLEMENTATION for exact source/tool versions,
commands, failure corrections, local test effects, logs and cleanup.


### RetroArch first hosted SDK correction — 2026-10-27

The initial `Broomm/retroarch` version/source jobs fail before their logic runs
because pinned Linux libXScrnSaver has only `out`, while its Devbox selector
requested `out,dev`. The sibling recipe/lock now request `^out`; token
permissions and caches are unchanged. An independent lint-job SDK audit covers
all four Unix architectures with retained diagnostics. The original fails on
both Linux targets, the fixed 64 selectors pass, all 17 regressions and workflow
lint pass, and actual version/source commands plus readback pass locally. A
new hosted/native Linux run is still required. Existing macOS artifacts and
Flutter/native application sources are unchanged. See
[distribution follow-up](docs/retroarch-distribution.md) and sibling evidence.

### RetroArch Linux/Windows correction and macOS timeout — 2026-10-27

The next hosted run reaches Linux SDL configuration and fails on missing XTest;
the sibling SDK/lock now include the verified `libXtst^out` on both architectures.
Windows tool paths no longer replace Git Bash with BusyBox in the runner; child
processes resolve their private tools explicitly. All 25 regressions, lint, 66
Unix SDK selectors and repeated local native macOS probes pass. The hosted macOS
ARM64 build/SDL probe succeeds but its frontend GET_STATUS times out; the cause
is still unconfirmed. Flushed frontend logging, owned-child failure sampling
and retained failed runtimes now provide evidence for the next run. Checks and
timeouts remain strict. See [the distribution record](docs/retroarch-distribution.md).
Existing macOS artifacts, Flutter application sources and trusted hashes are
unchanged. No hosted pass, commit, push or publication is claimed.

The subsequent Windows run confirms shell isolation, then fails one regression
fixture with WinError 206: its large inline diagnostic exceeds the Windows
command-line limit. The fixture now reads the same payload from a temporary
file and enforces the UTF-16 command-line bound on every host. All 25 tests pass
locally with the original diagnostic assertions retained. No production/build
code or native artifact changed; hosted Windows acceptance and the separate
macOS timeout remain pending. See the distribution record and sibling evidence.

The latest Linux jobs compile both upstreams and pass SDL input, then fail on a
hard PulseAudio startup dependency. The sibling Linux recipe now disables the
standalone Pulse backend, retaining native ALSA and SDL3's dynamic PulseAudio
route; loader auditing precedes startup and retains all missing-library data.
The exact hosted macOS binary passes locally, while its VM timeout remains
unconfirmed. Explicit loopback client binding, reply identity/full bounded
traces and owned-child UDP inventory improve that transport boundary without
relaxing checks. All 31 regressions, lint and local/exact-CI macOS native probes
pass, including new SDL dummy audio. Build/native results now remain independent
of packaging-test failure, which still blocks release. Native Linux rerun and
hosted macOS acceptance remain pending. No Flutter change, new macOS binary,
OS dependency installation or Git publication occurred. See the distribution
record and sibling `docs/ci-followup-4.json` for exact evidence and limitations.

The next hosted run `40575998429` confirms native probes and packaging pass on
both macOS architectures. Windows reaches RetroArch configure after SDL builds;
the recipe now bypasses its Unix-style executable lookup with explicit private
compiler/resource/pkg-config `.exe` paths. Linux's only remaining loader failure
is headless-host EGL: the probe conditionally provisions the existing locked EGL
loader in a private test directory, strips its SDK RPATH and retains strict
host-dependency auditing. Native Wayland/EGL and shipped packages are unchanged.
All 37 regressions and lint pass locally; corrected native Linux/Windows checks
await a hosted rerun. No Flutter change, new binary or Git publication occurred.
See the distribution record and sibling `docs/ci-followup-5.json`.

Run `40579927392` confirms native checks and packaging pass on both Linux
architectures and macOS ARM64. Windows compiles and passes SDL/feature checks;
its first UDP query receives Winsock 10054 before the emulator binds its port.
The probe now handles only that Windows port-unreachable response within the
existing deadline, retaining actual acknowledgment and live-child requirements.
All 41 regressions, lint and the actual local macOS frontend check pass. Intel
macOS failed earlier during Nix package-cache DNS/downloads; its recipe is
unchanged and needs a hosted rerun. Windows native frontend acceptance also
remains pending. No Flutter change, new binary or Git publication occurred.
See the distribution record and sibling `docs/ci-followup-6.json`.

Run `40582896434` passes all Unix jobs and both Windows native probes. The
remaining Windows failure is package metadata using native backslashes against
a forward-slash ZIP inventory. The recipe now serializes portable references
and explicitly rejects unsafe or missing entries. Real nested target fixtures
and a Windows-path roundtrip cover the boundary on every host. All 44 regressions,
lint and existing real macOS package verification pass locally. Exact Windows
artifact readback confirms the corrected references. New native Windows packaging
and publication remain pending. No Flutter or binary change occurred. See the
distribution record and sibling `docs/ci-followup-7.json`.

## Owner-requested local development cleanup — 27 October 2026

Removed the obsolete checkout-local library, accounts/settings, profile progress,
managed emulator copies, prototype data, supplied test ROMs, research sessions,
download/tool caches and generated build state. Retained the source tree, locked
environment definitions, signing material and current
`build/releases/Broomm-macOS-automatic-cores.zip`. Historical committed native
evidence remains; its deleted ignored fixtures need reprovisioning for reruns.
No application behavior changed and no new binary was necessary.

Before removal, the process inventory showed no Broomm/emulator/build writers,
seven existing development runtime locks were acquired, and production
configuration/symlink inspection found no references into the deleted roots.
Production's 1,546-file path/type/size/modification-time inventory was identical
before and after (SHA-256
`21457af55770f1bc3790ab0553a620ab38fe3930020004b268701808b80d087c`).
No production files, installed Applications bundle, Keychain entries or remote
RomM data were modified. The retained macOS ZIP still hashes to
`39dffc43d3ac6aea38ab560a52a7c9cb73e9d8159de84f77f12b2d305c0e13f9`.
Available disk space increased by approximately 131 GB; nominal deleted directory
sizes were larger because of shared/cloned storage. These are filesystem checks,
not a new application or gameplay verification run.

## macOS emulator setup portability — 28 October 2026

The owner reported PCSX2, ARMSX2 and PPSSPP setup rejecting valid downloads on
another MacBook. Their local re-signing was followed by exact comparisons with
signature bytes captured on the development Mac. Fresh official downloads match
here; deliberately different valid code-signing output reproduces the rejection
class. The friend's exact signing difference remains uninspected.

Reviewed archives retain mandatory source size/SHA-256 validation. Privately
re-signed output now uses macOS deep/strict/all-architecture validation, expected
file/link structure and its locally recorded executable hash, instead of a
separate SHA-256 inventory comparison with another Mac's signatures. Receipts
bind the result to the specific build's reviewed source archive. Existing raw
imports and receipts remain compatible. Logical emulator/state/Switch progress
identities stay stable across signature variations; cancellation, writer locks,
private staging, copy/receipt/publication readbacks and progress retention remain.
The shared correction also covers Dolphin, DuckStation and Eden signing recipes.

Static analysis and all **415 Flutter tests** pass on macOS 27.0.1 / Xcode 27.1.
Three new signing regressions and an expanded state-compatibility case cover
different valid signatures, restart/source-free reuse, damaged resources,
unreviewed provenance, bad downloads and cancellation. Real pinned PCSX2 2.8.2,
ARMSX2 nightly-20261023 and PPSSPP 1.20.4 install with alternate valid signatures,
open private no-game configuration processes and exclude competing writers.
These are native setup/process checks, not fresh gameplay or friend-host
acceptance. No owner data or RomM progress is modified. Astris/Citra MMJ and
their default-selection work remain stashed. See the [walkthrough and evidence](docs/macos-emulator-signing.md).

The fresh [macOS package](build/releases/Broomm-macOS-portable-emulator-setup.zip)
is **20,477,225 bytes**, SHA-256
`c6732b81b0cf422756fe7b9f3b9f2221ecc93f2cdfaf12334f89c880cc4e28cc`.
The app and three bridges are universal; archive integrity, source and
fresh-extraction deep/strict/all-architecture signatures, and exact setup/bridge
readbacks pass. This portable local build uses production Application Support
storage and ad-hoc signing, with development self-installation disabled.
No emulator, game, firmware, credential or progress payload is bundled.

Before the requested Git publication, the updater was also corrected to use the
actual `Broomm/broomm` origin. Public API inspection showed distinct release IDs
and revisions in the old personal and organization repositories. Older installed
clients remain pointed at the personal repository and need one manual
organization-release installation before using this update stream. Two new
regressions verify organization API discovery/asset selection and rejection of
old or unrelated publishers. Analysis and all **417 tests** pass. The local
package was rebuilt; incremental compilation required refreshing the
project-owned App.framework and outer ad-hoc signatures before source and fresh
ZIP extraction signature checks passed. This does not change CI signing policy.

## Independent Open emulator and Azahar bundle launch — 28 October 2026

Open emulator now hands the no-game application to the OS and leaves Broomm
visible and navigable. It retains no emulator process, output subscription,
readiness/exit polling or game-active state, does not restore focus on exit,
and does not require that app to close before Broomm quits. Repeated activation
coalesces only a pending launch request; request failures are visible and allow
retry. Private profile settings and all gameplay supervision remain unchanged.

Complete macOS bundles use Launch Services with literal arguments and explicit
private environment values; the portable melonDS executable uses detached
startup. Azahar 2126.1.2 warns when its parent is not PID 1 and recommends opening
its app bundle. Its actual corrected launch has parent PID 1. Existing native
interop acquires both file locks inside the independent configuration process,
refuses conflicts nonblockingly and applies the existing private write policy
through the macOS sandbox API. No emulator monitoring or new dependency/service
is introduced. Installer-only lock and RPCS3 teardown behavior are preserved.

Analysis and all **421 Flutter tests** pass. Three UI/model regressions cover
window/session/shutdown behavior, retry and pending-request coalescing. Native
fixtures verify private writes and coordinator conflicts/linked paths; the latter
uses a held production lock plus a successful unlocked control. The four native
configuration tests also pass under UBSan trap instrumentation, and Clang static
analysis reports no findings. Five existing native installer regressions pass
independently. Real Azahar, PCSX2, ARMSX2 and PPSSPP apps open in disposable
profiles, with Launch Services parenting and actual native lock ownership
verified through read-only POSIX queries. Other emulators/hosts, camera behavior,
gameplay and owner visual/controller acceptance are not newly established.

The fresh universal macOS package is
[Broomm-macOS-independent-emulator-launch.zip](build/releases/Broomm-macOS-independent-emulator-launch.zip),
**20,480,144 bytes**, SHA-256
`efc4bef497e693c297e4d52efd7770af77473101ce809519905f6ed017c9b4c4`.
ZIP integrity, source/fresh-extraction deep/strict/all-architecture signatures and
exact guard readbacks pass. It uses production Application Support storage,
ad-hoc signing and disabled development self-installation; no owner or RomM
progress was modified. Paused Astris/Citra MMJ/default-selection work remains
excluded. See [walkthrough and evidence](docs/emulator-opening.md).

## Android parity investigation — 2026-10-30

The owner requested investigation before implementation after finding Android
cloud progress unavailable in practice. The [per-app audit](docs/android-parity-audit.md)
covers all nine Android adapters, source-level storage/provider access, save and
state formats, CIA/WAD/NSP installer boundaries, BIOS/firmware provisioning,
APK acquisition and ARMSX2 package variants. It distinguishes the four existing
unverified save routes from missing integrations and does not count downloads or
launch-only support as parity. Stable-folder profile swaps and device acceptance
are proposals; no behavior, dependency, emulator installation or user progress
was changed by this audit. Android runtime verification remains outstanding.

## Android APK installation and connected saves — 2026-10-30

The owner authorized APK acquisition/detection and reliable save folders, and
accepted explicit save/close confirmation on returning from an external app.
The [walkthrough](docs/android-installation-and-saves.md) documents the exact
one-time setup for all nine adapters and the remaining native prerequisites.
ARMSX2 detects `com.armsx2` and `com.armsx2.nightly`, preferring enabled stable;
recovery and folder identity retain the original package. Official APK downloads
have bounded redirects, progress, cancellation and partial-file cleanup before
Android's installer confirmation. DuckStation retains its official store flow;
PPSSPP Gold is detected without downloading a paid entitlement. Actual package
readback, rather than installer handoff, establishes success/default selection.

One stable folder per emulator/package serves every Broomm profile. Disposable
setup probes verify writable replacement. Private working/original snapshots,
durable journals and checked publication isolate each profile/game while
preserving standalone emulator data. All nine adapters now resolve ordinary
saves, with matching states for the eight apps that provide them. APK/ABI/core
identity separates both local and remote state groups; cached fingerprints avoid
rechecking unchanged APK/core bytes on every launch. Ambiguous console identities,
paths outside the grant and changed external data fail without adoption. Legacy
MMJ journals remain recoverable; unprovenanced legacy states stay local.

Returning offers **Finished? Sync progress**; explicit confirmation is enough
without emulator-process checks. Broomm still serializes its own transfers.
Offline capture uses existing sealed cloud pending data and BROOMM history.
Restart recovery can reconnect the original revoked folder or explicitly finish
without further native writes/upload, preserving recovery copies. New Play
requires a connected save folder instead of silently starting local-only.
BIOS/firmware provisioning and new content installers remain later work. No
additional Wii update integration is required; existing desktop WAD/DLC remains.

Analysis is clean; all **455 Flutter tests** pass, including **35 focused Android
cases**. All nine Kotlin files compile against the pinned Android/Flutter APIs;
only two existing `versionCode` deprecation warnings remain. These checks include
controlled real Dart files/cloud history and recovery, not native Android SAF or
emulator execution. No APK was built and no Android device was available. No new
runtime dependency or OS package was installed, and production/RomM progress was
not modified. See the [evidence record](docs/android-installation-and-saves.json).

The fresh universal [macOS build](build/releases/Broomm-macOS-android-saves.zip)
is **20,613,929 bytes**, SHA-256
`f17604056100722f17096b6e62d4f25d321cac19f5a76e2d16da44409954a3a6`.
Version **0.1.4 (1006)** uses production Application Support storage. Archive
integrity and source/fresh-extraction deep/strict/all-architecture signatures
pass; all seven Mach-O payloads contain ARM64 and x86_64. The build is ad-hoc
signed, not notarized, and does not establish Android device acceptance.

## Windows test fixture portability correction — 2026-10-30

The owner-supplied Windows log for `d870e0a` exposed four MMJ fixture failures
and one Astris assertion failure. Fake Android inventory keys used Windows
separators; a native package filename assertion assumed POSIX separators. Both
fake providers now use decoded URI segments, retained-file checks use URI leaves,
and the Astris check verifies the exact owned directory URI plus file existence.
No application behavior or production validation changed.

Three new portable cases exercise drive-letter and UNC Windows paths, encoded
names, POSIX names and rejection boundaries on every host. All **33 affected
tests** and **458 total Flutter tests** pass locally, with clean analysis and
formatting. Native Windows execution remains owned by its existing CI job; local
macOS success is not Windows acceptance. No retries, skips or timeout increases
mask the supplied failures. See the [diagnosis and reproduction](docs/github-releases.md#android-provider-fixture-corrections--2026-10-30)
and [evidence](docs/windows-test-paths.json). The runtime sources and verified
[macOS package](build/releases/Broomm-macOS-android-saves.zip) are unchanged.

The native `d314d27` follow-up still reports Windows failure, with full-size save
checks passing. Detailed log access is unavailable through the normal repository
credential helper. CI now retains Flutter JSON reports and emits bounded public
failure annotations with its built-in GitHub reporter plus a small SDK-only
reader. A deliberate failure preserves exit status 1; all **461 tests** pass
locally with the new reporting path. Three reader regressions, analysis,
formatting and workflow lint pass. No unidentified Windows failure is treated
as fixed by that local result; the next native run owns that evidence.

The `1d4b545` diagnostic run exposes two MMJ capture/recovery failures at Windows'
directory-enumeration path limit (276 characters), with the original separator
failures absent and full-size saves/native updater passing. The checks job now
uses the runner-owned short `TEMP`/`TMP`, with a shorter MMJ fixture prefix;
the observed deepest listing becomes 252 characters. This affects test scratch
storage only, without system changes, relaxed validation or larger timeouts.

Windows run `8b6ea59` has no remaining MMJ failures; full-size saves and the native
updater pass. It exposes one artwork-fixture cleanup failure from a live file
image. Teardown now finishes decoding, unmounts, clears cached/live streams and
pumps their disposal frame before deletion. Both new visible/cache-only file
regressions fail with the old cleanup and pass with the fix; all six artwork
cases pass locally. Production application sources remain unchanged.
