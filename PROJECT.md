# Broomm product specification

## Purpose

Broomm provides a console-like experience for browsing, installing, and playing games from a user's RomM catalogue. The application is native Flutter and targets Windows, macOS, Linux, and Android. Initial development and hands-on verification focus on macOS and Linux. Windows and Android remain product targets, with an intentionally simpler emulator handoff on Android.

The UI is heavily inspired by the PS5 home screen and Store: a prominent horizontal game/app row, a focused selection, rich game artwork, clear primary actions, and a consistent controller navigation model. Use Broomm branding and original interface assets.

Use the existing mint infinity mark as Broomm's application icon on Windows,
macOS, Linux and Android, in every build mode. Preserve the dark teal treatment
and the mark's proportions. Provide native sizes and Android adaptive/themed
variants; keep the checked-in artwork and reproducible rendering recipe together.

## Home and Store

- Home keeps **Game Store** first in its main rail, followed by installed games in descending interaction order. A verified installation and a successful emulator launch each count as an interaction. Recency is device-local and shared with the installation across permitted profiles on the same server. Existing installations use their recorded completion date. The current selection follows the game as the rail reorders.
- Put **Broomm settings**, **Emulator Settings**, **Remote screen**, and the conditional **Downloads** and **Update Broomm** shortcuts in a compact row above the selected tile. Start the row with both settings shortcuts at the tile’s fixed left edge. Show the name next to the icon on each settings shortcut. Profile selection and connection setup remain separate flows.
- The Store browses the connected RomM catalogue, with artwork, game details, search, and platform/category browsing. Related ROM versions appear as one game entry using RomM's metadata grouping. Before downloading a grouped game, let the user choose the release using its filename/region/revision tags. Preserve the selected ROM's identity and permission checks. It provides installation actions for that catalogue; purchases and a separate commercial marketplace are outside this specification.
- A game appears as playable on Home only after its installation succeeds. Partial downloads must not become playable entries. Downloads form a persistent queue, with a configurable maximum of 1–6 simultaneous game transfers (default 3) and a Downloads shortcut above the rail while active, queued or failed entries exist. Each job has independent progress, cancellation, retries and removal. Separate private transfer stages can overlap; shared library publication and emulator content mutations remain serialized and OS-locked. Removing a failed download discards its partial payload and selected artwork, preserving any already completed base game and all progress. Do not display a persistent transfer overlay. Always validate complete transfer sizes; an optional full game-checksum scan is off by default. This setting does not weaken firmware, add-on, save or executable validation.
- Installed games appear on Home like console games, with a clear Play action and relevant installation or synchronization status.
- Official Broomm releases check `Broomm/broomm` on GitHub at startup and every six hours. When a newer release has a complete package for this host, show **Update Broomm** in the Home shortcut row while preserving the current selection. Activating it starts a controller-navigable download, integrity check, installation and desktop restart. Settings provides a manual check and Stable / Release candidates / Match installed release channels; the default follows the installed release. Do not install without activating the update action, offer downgrades, or automatically replace development/PR builds. Preserve all game, emulator, account and progress data. Finish/checkpoint active work before exit, refuse unsafe/read-only installation layouts, retain the previous desktop bundle for recovery and never overwrite a foreign destination. Failed preparation must allow retry and identify its phase, with redacted operational diagnostics. Android uses its user-confirmed system package installer and retained signing identity. This application-update feature does not change the manual/setup-JSON policy for emulator updates.
- When a download is queued with a SteamGridDB mapping, immediately offer sequential controller-navigable artwork pickers while transfer continues: square PNG grids for the Home tile, heroes for the background, then an optional game logo. Show image dimensions. Persist choices independently of payload transfer. Display the available logo beneath the tile, normally above Play and Options. Align the artwork and stacked actions with the selected tile’s left edge, including the Game Store title and Open button. Home stays within the viewport without vertical scrolling. If the logo and actions cannot fit stacked, put Play and Options to the right of the logo and align their bottom edges. Preserve the logo’s aspect ratio and fit it within the available space. Show the selected game name next to the platform badge. Skipping, missing artwork or a provider failure must not discard a game or existing selection. SteamGridDB uses a separately configured secure API key; do not expose or repurpose RomM credentials.
- Horizontal Home navigation settles the selected tile at a fixed point near the left edge, with room for its focus outline. Include space at both ends so the first and last tiles reach the same point. Dragging the rail settles on the nearest tile. Controller text entry uses a Steam-inspired keyboard docked inside the existing window, editing the original input. Use ortholinear rows on a shared column grid, with both Shift keys two columns wide. Up/Down preserves the selected column through wide controls such as Space; Left/Right moves between adjacent keys. Provide visible controller shortcuts: Y inserts a space, X deletes backward, holding L2 applies Shift across typed characters, R2 submits, L3 toggles Caps Lock and L1/R1 move the caret. Start remains a submit shortcut. These actions apply only to the active dock; releases, disconnection and loss of app focus must not leave Shift stuck or edit a covered field. Pointer activation types inline; keyboard navigation requires Enter to edit and Escape returns to navigation with focus retained. Do not open a separate keyboard dialog or duplicate the input.
- A selected/hovered Home game shows its hero top aligned over the existing background, covering 75% of the screen height with aspect-preserving cover/zoom and a transparent bottom fade. Keep the current background visible through the fade and below the image. If the image overflows horizontally, begin cropped against the left edge, pan slowly to the right edge, pause, then pan back and pause again. Retain top alignment, restart at the left for newly selected artwork, and keep fitting images still. Reduce motion holds the left crop stationary; hidden applications or muted rendering pause the pan. Without selected artwork, retain the cropped-poster tile and existing background.
- Fetch the platform illustration from the game's RomM server after a verified installation. Reuse it across games on that server and offline. Show it inside the Play button, to the left of the label, including for games without a logo. Existing playable games can acquire the icon on selection while online. Keep the platform badge and game actions usable when the image is unavailable.
- Enlarge the selected square Home tile gradually, respecting reduced motion. Place the selected game's title beside a white platform badge at the tile's lower-right edge. Let titles wrap and move the caption below the rail when the space beside the tile is insufficient. Use familiar abbreviations such as PS1, PS2, PS3, GBA and N64 and preserve short names such as Switch. Ellipsize long platform labels. Preserve accessible tile labels, actionable installation issues and the side-by-side Play and Options actions.
- Give focusable controls a consistent, thick mint-to-teal gradient outline separated from the control by a visible gap. Paint the outline above all UI content, including adjacent controls, elevated surfaces, and the controller keyboard. Shrink the outline toward a small hollow circle while moving its center to the destination control, then expand into that control's rounded outline. Move and shrink concurrently. Arrival interrupts shrinking and begins expansion immediately; a new focus target interrupts expansion and shrinks from the currently visible pose. Use native rounded rectangles with constant stroke width. Keep the moving ring and destination aligned during scrolling, resizing and UI scaling without restarting the motion clocks. Nearby moves have consistent directional pacing, including across portrait cards; longer jumps accelerate within a bounded duration. Controls sharing a center resize directly. Slowly rotate the gradient continuously while focus is visible, including when the control is stationary. First focus appears immediately; reduced motion makes focus changes immediate and freezes the gradient. Keep the ring aligned while the control moves or scales, pause color animation when the app is hidden, and clear it when focus leaves the interface. Directional navigation joins the top shortcuts, game rail, actions and footer. Keep the profile at the bottom right. While offline, place a focusable retry icon beside the profile. Notifications remain transient top-left cards without shifting layout or taking focus.
- Select on a selected/hovered Home game opens a menu with **Select Artwork** and **Delete**, plus **Download Updates and DLC** for implemented integrations. Provide keyboard, pointer and touch alternatives. Artwork selection repeats the same workflow using the current RomM mapping. Confirmed Delete removes shared local game files, installed updates/DLC and selected artwork for that server across profiles, preserving every profile's saves/states and all remote RomM content. Native content still used by another installed version is retained. Interrupted cleanup must remain identifiable and retryable.
- Removing an installed game must distinguish local game content from saved progress. Uninstalling content does not silently delete any profile's saves or remote RomM files.
- Catalogue failures and lost connectivity must be visible without turning an installed library into an apparently empty one.
- First use asks for a server address, verifies RomM compatibility, then signs in to an account before opening Home. Subsequent launches retain the server-first, server-scoped profile chooser. Home uses a horizontal rail with a prominent selection and primary action; the Store has collection picks, cover art, game details, platform filtering and server-side search.
- Every flow, including server/login text entry, filtering, settings and error recovery, must work with controller focus and an on-screen keyboard. Controller activation opens that keyboard. Pointer/touch selection starts inline editing. Keyboard navigation focuses a read-only field; Enter starts inline editing and Escape ends it while retaining navigation focus. Changing input devices must work within the same session.
- Directional navigation follows rows and columns, keeps the selected control visible and stops at their edges. Home's primary action returns to its selected tile. Returning from a dialog restores its invoking control; completed background work must not steal newer focus. Screen, focus and scrolling motion respects both the saved reduced-motion preference and the platform accessibility setting.
- Focusing a scroll view's first or last control row reveals its beginning or end, including headings and trailing content. Focused cards remain fully visible when they fit; when a card or surrounding content exceeds the viewport, keep the active control visible. Arrow/controller directions follow the rendered arrangement, including buttons that wrap onto separate rows in smaller windows.
- Show transfer progress, cancellation, failures and completion. Cancellation/retry may restart the transfer; never expose partial content as a completed game. Completed downloads offer Play for implemented platform/build integrations; other platforms remain browsable and downloadable without claiming launch support.

## Application settings and Linux launcher

**Broomm settings → Appearance → UI scale** changes the size of the whole
Broomm interface, including its controls, game logos, overlays and controller keyboard.
Persist the setting on this installation and honor platform text sizing.
Both **UI scale** and **Logo scale** use independent sliders from 25% to
400% in 25 percentage point steps. Show the selected percentage while
dragging and apply it on release. Controller and keyboard directions adjust
one step at a time. Keep existing 90% and 110% values until edited.
When a small window limits enlargement, show the applied UI scale and
restore the requested size automatically when space permits.
Logo scale combines with the overall UI scale and defaults to 100%. **Logo spacing** has two closer and two farther presets around the
existing default. Persist it with the appearance preferences and fit the
artwork and controls within the available height.

Broomm settings includes an **Application** section on every host. Linux adds
**Install to Launcher**: explicitly install a current-user Desktop Entry for
the running executable, respecting absolute `XDG_DATA_HOME` and otherwise
`$HOME/.local/share`. Use the existing Broomm icon and application identity.
Recommend closing Broomm and reopening it from the launcher after installation.
Keep the extracted application bundle in place; running the action again updates
the launcher after moving it. Do not relocate the bundle, require root, change
global associations, or touch games/progress. Try GNOME's per-file custom-icon
metadata for this executable; unavailable metadata must not prevent installation.

Desktop hosts also provide **Add to Steam**. With Steam open, signed in, and CEF
debugging enabled locally, explicitly add/update a non-Steam shortcut for the
running Broomm bundle, including the approved cover, horizontal grid, hero,
transparent logo and regular application icon. Scope ownership to the active
Steam account and exact launch target; preserve unrelated shortcuts. Repeating
the action refreshes the same shortcut and can update its path after relocation.
Bundle the artwork, use Steam's live CEF APIs rather than editing its shortcut
database, and retain interrupted work for safe retry. Explain unavailable CEF
and partial completion in Settings. Do not automatically enable debugging or
restart Steam. This desktop-only action is absent on Android.

## Profiles and shared installations

Each Broomm profile represents an account on a saved RomM server. Broomm remembers multiple servers, but only one server can be active at a time. Users select a server first, then choose one of the profiles known for that server or add a profile. Use the server-scoped profile selection, explicit activation, and focus behavior in Teddy as the reference; see the [profile flow](docs/profiles-and-servers.md).

Profiles share the installed ROM/game files. Saves, save states, and other writable game data are separate. Authentication and profile preferences are account-scoped; emulator configuration stays within Broomm's own storage. Account identity includes the server as well as its user identity; matching usernames or remote numeric IDs on different servers do not merge profiles.

Remember reusable authentication independently for each server/account. On Linux, default to an owner-only, unencrypted Broomm credential file. Offer the system keyring as an explicit opt-in in Application settings. macOS uses Keychain. Never persist the password or OAuth access token in settings. Choosing a known profile restores its refresh token or client token without another password while RomM still accepts it. Profile switching retains that credential; explicit device sign-out removes it without deleting profile metadata or progress. Storage/network failures remain visible and do not masquerade as a missing account. Startup still requires explicit server/profile selection.

API key pairing accepts RomM's eight-character alphanumeric code. Normalize lowercase and hyphens as RomM 5.4.0 does; never restrict pairing entry to a numeric keypad. The returned token still requires authenticated account verification before profile association.

Switching servers or profiles must not redirect progress or pending uploads to a different account. Inactive servers retain their saved profiles, installations, and pending progress. Only the selected server/account supplies the current catalogue and authenticated work. Locally available games and progress remain usable offline for a known profile; connectivity failure must not erase them. Online permission revocation is distinct from being offline; shared local content does not override RomM catalogue permissions.

The initial RomM integration target is **5.4.0**, with the owner's instance at `https://romm.docubi.casa`. Support for older releases is outside the initial target.

## Installation and emulator setup

Broomm provisions managed emulator installations shared across its profiles. Users can instead select an existing system-wide executable for a platform. On desktop, **all configuration used for a Broomm session remains local to Broomm in either case**. Never change a system-wide installation's configuration, user profile, libraries, or executable. An adapter must supply a verified Broomm-local configuration/data root before it can support that executable.

Automatic provisioning is driven by **setup JSON files**, following PGCS's manifest-based model. Emulator updates are never automatic. Users update a managed emulator manually, or explicitly obtain a newer `setup.json` from Broomm and import/install it through the app. Broomm reads that file and performs the requested installation/update. Selecting an existing system executable does not authorize updating it.

RetroArch has one shared managed frontend. Setting it up under a platform downloads only that platform's core; it does not configure the other platforms. Later platform setup reuses the frontend and keeps previously installed cores and progress. Normal Home setup and imported-recipe card reviews follow the same rule. Explicit developer/bulk setup may still select all cores.

Bundle usable delivery recipes with the application, independently of a developer checkout. Normal supported setup must complete inside Broomm without asking users to obtain an external pack or import a setup JSON. Download available, reviewed emulator/core versions after explicit setup confirmation. Keep optional custom/offline imports for users who choose them. Check the downloaded package SHA-256 once before extraction, then check safe structure and the required executable architecture before publishing. Do not hash every extracted file again for a verified package or on ordinary launch. Retain macOS signature preparation/verification and metadata-bound native build identity. Extracted-folder imports without a verified package still need their reviewed fingerprints. Unavailable reviewed builds must be reported rather than silently replaced with an unverified rolling version. Retain usable installed cores until explicit setup, preserve ordinary saves, and isolate incompatible local save-state builds.

Emulator Settings lists every platform reported by the active RomM server, with supported emulator cards beneath each platform and an explanatory empty state where none is supported. Only configured emulators can be defaults; a platform with none configured has no default. Successful setup makes that emulator the default, including when another emulator was already configured. Users can subsequently select another configured alternative. Home Play uses that choice. Setup review and confirmation expand inside the selected card. Configured cards also offer confirmed removal of the shared managed application and installation resources, preserving all profile configuration, saves/states and shared game files. Removal explains effects on other platforms sharing the same emulator and cannot run during a game.

Give the default emulator card a green outline. Configured cards offer **Open emulator**, without a game, for changing this profile's private Broomm settings. Hand the application to the OS and leave Broomm visible and navigable. Do not treat it as a game session, watch its lifetime, wait for its exit, restore focus on exit or require it to close before quitting Broomm. Keep the same profile-local data as gameplay and passive native file locks protecting concurrent writes. On macOS, launch complete app bundles through Launch Services, including Azahar; the private portable melonDS executable uses a detached launch. Do not run controller preparation or change system installation preferences for this action.

On Linux, open Broomm fullscreen at the resolution exposed by Gamescope
when running in its session. An ordinary desktop Steam launch keeps the
normal window size.

On every desktop, check Broomm's current fullscreen state when the player
chooses Play. If fullscreen, request fullscreen gameplay for that launch,
including when the player entered fullscreen manually. A maximized window
does not count. Keep existing behavior when windowed and keep the required
two-window Remote screen layouts. Leave **Open emulator** independent.
Preserve private display preferences and allow the player to change mode
during gameplay without forcing it back on resume.

The initial emulator roster is the concrete PGCS roster: RetroArch, PCSX2, ARMSX2, Dolphin, DuckStation, RPCS3, PPSSPP, Vita3K, xemu, melonDS, Azahar, Cemu, and Ryubing. The owner additionally selected **Eden** as a Nintendo Switch alternative, **Astris for macOS** and **Citra MMJ for Android**. See the [emulator inventory](docs/emulator-support.md) for systems and host distinctions. Tight support for this small set takes priority over a general-purpose emulator framework.

PlayStation uses DuckStation with profile/game-private whole memory cards. PlayStation 2 offers PCSX2 and ARMSX2 where supported by the host/build; both use the same ordinary memory cards for a given profile/game, with separate emulator settings and build-specific save states. Missing BIOS images can be obtained from that platform's RomM firmware catalogue, preserving existing private firmware. Normal native settings remain within Broomm. Alternate executables must not cause progress to cross profile boundaries or make incompatible save states appear interchangeable.

All desktop emulator pause adapters must preserve pauses made inside the emulator
during normal gameplay. Broomm's pairing/menu/disconnect gates still enforce
Pause; Resume is an explicit gate-release transition, not a continuously enforced
gameplay preference. Re-publishing active controller routes must not undo a
native pause. Temporary controller-port changes may resume only a game that
Broomm itself paused for that change. Android's external-app handoff does not
intercept emulator pause.

PSP uses PPSSPP with a profile-private memory stick, one PSP controller and the normal loading/pairing/menu/disconnect flow. Native savedata directories travel as ZIPs, preserving their console files and excluding Broomm-owned static DLC. Save states require the same executable, game revision and host compatibility group. Native ISO, CSO and PBP identities must be verified rather than inferred from filenames. PSP content in RomM must identify its native `PSP/GAME` or `PSP/SAVEDATA` destination, directly or inside a ZIP; game-specific update execution is distinct from installing those files.

Switch alternatives retain separate private emulator configuration, console accounts and installed-content records. Ordinary cloud exports use the same logical save/device format, so changing the default does not create a separate cloud history. Preserve native account identities; map the game's files into the selected console's existing save boundary. Prepare known installed updates/DLC for a newly selected default before launching. Eden consumes native NAND content rather than Ryubing selection JSON. State support and build/host verification remain specific to each backend; an upstream experimental build is not a compatibility guarantee.

The RetroArch console routes use pinned cores selected per platform, with each profile/game/core's writable data kept separate. Save states require matching frontend/core builds. Special peripherals and arcade ROMset dependencies need explicit coverage; sharing a frontend is not evidence that every core or game is supported.

RetroArch progress integration must follow the pinned frontend/core's observed native filenames and option precedence. Dreamcast VMUs are private per game on every controller port; shared system VMUs are not an acceptable automatic cloud boundary. Preserve legacy cards during migration and do not guess ownership when several historical games could share them. Platforms/cores without an ordinary cartridge-save interface can retain matched local save-state support. Explain when a platform has no ordinary cloud-save format.

PS4 has no built-in emulator or shadPS4 recipe for now. It remains normally browsable and downloadable, with no platform-specific restrictions added. A generic user-defined emulator setup JSON facility is a future extension beyond the current pinned-roster importer.

On macOS, PS3 also offers the Intel RPCS3 distribution as a separate selectable emulator, including execution through an already installed Rosetta on Apple Silicon. It can be set as the platform default independently of the native ARM distribution. Both use the profile's Broomm-owned ordinary PS3 data, firmware, updates and DLC; retain separate executable releases and architecture-specific compilation caches. Broomm must not install Rosetta or change a system RPCS3 installation. The alternative enables owner compatibility testing; improved compatibility or performance is not presumed.

Downloading a supported game also discovers, downloads and installs its updates and DLC from RomM's game-file manifest. Recognize `updates/`, `update/` and `dlc/`, including their API content categories. Start with Nintendo 3DS/Azahar and decrypted, unpacked CIA packages. Verify that packages match the base title/region. **Download Updates and DLC** refreshes an installed game's manifest and reconciles differences without downloading the base game again. Repeat checks avoid unnecessary transfers/imports and repair damaged Broomm-owned installed content. Keep the completed base game and progress if add-on work fails, and show a retry action. Apply shared content to each account's private emulator storage before gameplay; keep saves and states private. Do not launch the game while its installation is being applied. Other emulator/host integrations require their own validated import adapters.

Wii/Dolphin package support includes WAD game channels, channel updates and DLC, with owned ticket/content cleanup and retained base/DLC progress. Exclude system/IOS WADs. Switch/Ryubing support includes NSP updates/DLC selected from native content metadata. Before first use, missing Switch resources can be installed from exactly one firmware ZIP, `prod.keys`, and `title.keys` in that platform's RomM firmware catalogue. Validate them, preserve configured resources and retain packages still referenced by another installed game/profile. Emulator and firmware updates remain user-initiated.

Required firmware, BIOS, keys, and emulator-specific setup must be explained in the product. If a PS3 launch lacks configured firmware, automatically look in the active RomM platform's BIOS/firmware catalogue, download a uniquely identified PUP, verify its checksum, and install it into Broomm-managed storage. Reuse installed firmware across private profiles without changing system installations. Explain missing, ambiguous or unusable resources. This authorization does not extend to fetching keys or firmware from unrelated services. Existing user configuration and saves must be preserved.

PS3 also supports the update/DLC workflow using region/title-matching PKG packages and associated user-provided RAP files. Install privately, reconcile differences from RomM, and remove owned native content when deleting a game while preserving savedata and content still used by another installation. Support extracted PS3 games and ISO images. Download an encrypted ISO's adjacent `.dkey` with the game, retain its matching stem and directory, and let RPCS3 consume the sidecar through its native ISO reader. Do not put key contents in arguments, logs or shared configuration. Nintendo DS uses melonDS and supports importing ordinary raw DS save files for cloud-save testing.

RPCS3 package ownership applies to individual package files: a title directory can also contain files created by the game. Preserve those files during add-on install, repair and removal. Retain pre-existing overlapping files before replacing them, and restore them when Broomm's last package owner is removed. An independently running Broomm instance keeps its download lock; other instances should still display the persisted queue read-only and offer refresh/recovery after the writer exits.

Linux RetroArch core setup uses the current official Libretro downloads at the
time of an explicit setup. Mutable nightly archives must not be rejected for
having a different historical size or checksum. Record the installed library's
actual identity, retain existing saves and separate incompatible state builds.
Startup and gameplay do not fetch newer cores. This exception applies to core
delivery; executable builds used by concrete native bridges remain reviewed.

Offer **Reset all emulators** at the top of desktop Emulator Settings, with a
controller-accessible confirmation. Remove managed applications and setup
downloads and reset native settings/caches across profiles. Preserve all local
saves, save states, console identities, installed game content and pending cloud
sync, as well as games, artwork, accounts and remote content. Reset known settings
locations rather than deleting whole native user/NAND trees. Restore Broomm's
default configuration without replacing progress. Active writers block reset;
interrupted resets remain visible and can be resumed without valid setup records.

## Starting and controlling a game

On desktop, before gameplay, show a controller setup screen that lets users assign connected controllers to player 1, player 2, and further supported ports. While the emulator initializes, show an explicit loading screen. Only show pairing slots and detected controllers once initialization is complete and players can actually join; a disabled or empty pairing screen must not stand in for loading. The screen must show what the chosen emulator can actually apply, identify ambiguity, and allow a controller test. Player slots reflect the selected emulator/system's real limits.

The original Flutter prototype uses the six supplied test ROMs as a static library. The application also launches completed RomM downloads, with a platform-specific entry-file chooser when necessary. On desktop, **R3 + Select/Back** opens the paused **Settings overlay**. Once the emulator has taken focus, switching to another application pauses gameplay and opens this same menu. Preserve connected players, their order and their mappings until a real disconnect or an explicit pairing change. Focus **Resume** first. Move between **Resume**, **Controller pairing** and **Close game** with the D-pad or left stick, and press A to select. Resume returns directly to gameplay with the assigned controllers. A single Start press dismisses the settings overlay and resumes play. **Close game** uses normal session shutdown and progress finalization. The controller pairing option reuses the pre-game pairing screen, applies changes without restarting, and automatically reopens pairing when an assigned controller disconnects. At least one connected player is required to begin or resume. Retain the local controller lab as a separate diagnostic route.

The pairing screen uses large live diagrams of the target platform's controller, illuminating the controls to which the joined source is mapped. L1 + R1 joins; after joining it cycles controller types on systems with multiple types (Wii and prelaunch Wii U). L3 + R1 swaps both A/B and X/Y together, independently of controller type. L3 + R2 toggles gyro for the joined player, including during gameplay, without disabling accelerometer input. Upright Remote and Remote + Nunchuk use relative right-stick pointing when gyro pointing is disabled or the source lacks the necessary sensors. Broomm guesses the initial orientation from the source controller family. Holding Select removes a controller; holding Start applies/starts or resumes. Short button presses, including Start/Select, remain available for testing. Initially show only Player 1; each join adds its tester and the next join card, bounded by the platform's player limit. Wii supports upright Remote, Classic, Remote + Nunchuk and horizontal Remote with one large active tester, all four illustrated choices along the bottom, and live configuration changes. Supported source controllers also provide accelerometer/gyro input to motion-capable targets, scoped by what the emulator runtime actually exposes. Motion follows player assignment independently of face orientation and becomes neutral during pairing, disconnection or failed readings.

The pairing UI must stay responsive during emulator output and live controller updates. Fit the player cards, live diagrams, and actions to the available screen space without scrolling the pairing screen. Hide motion bars when gyro is inactive, including disabled, unavailable or unreadable gyro and target types that do not use it. Accelerometer routing remains independent of that display rule.

The desktop prototype keeps ordinary window decorations and the user's chosen window size across its screens. Returning from gameplay must restore Broomm after either normal emulator exit or failure. Unknown controller/pause state must remain visible and recoverable. Console controller sockets must reflect paired players; exposing stable host input routes must not create extra connected players in a game.

On macOS, detect the game window's fullscreen mode whenever Broomm opens
controller pairing or the paused menu, including when the player entered
fullscreen during gameplay. Hide the fullscreen emulator to show Broomm.
Leave a native fullscreen Space as needed and restore the same window to
fullscreen on resume. Preserve the user's fullscreen preference and keep
the game paused until its presentation mode and activation are confirmed.
Log failures to confirm launcher visibility while presenting a menu and try
the overlay fallback. Keep the menu free of window visibility diagnostics.

For supported pinned RPCS3 builds, show the native loading dialog's file/module counters and current-phase progress in Broomm. Use an indeterminate bar when counters are absent or between phases; readiness still requires the existing input/pause acknowledgment. Do not capture emulator windows: the owner canceled the live-preview direction. Preserve the owner's RPCS3 performance settings.

Joining, leaving, reordering players, choosing layout/presets, confirming, cancelling, and resolving routine errors must work with a controller. Device disconnects and reconnects need understandable feedback. An assignment shown as confirmed must correspond to the input route the emulator will consume.

A central desktop launch flow is **Steam → Broomm → emulator**, with both gameplay and Broomm settings/controller pairing available to the player. Support Steam Big Picture on desktop and gamescope-based Steam Gaming Mode, including Bazzite's handheld/HTPC edition. The settings/pairing goal is a menu over the emulator's game presentation without manual desktop window management. A separate-window macOS prototype does not establish that integration.

The whole Broomm interface must be navigable with a controller, comparable to Steam Big Picture. This includes Home, Store, Settings, profiles, installation progress, launch preparation, and conflict resolution. Text entry needs an accessible on-screen or platform keyboard route. Keyboard, mouse, and Android touch remain supported inputs.

Broomm permits **only one active game session at a time**, including across app instances sharing its data. Starting another game requires the previous session's writer to stop. Server/profile changes cannot change a running session's ownership; the initial UI keeps those changes unavailable until the session ends. Pending uploads may outlive that session and retain their original owner.

The agreed Linux implementation order is RetroArch first, then standalone
emulators. A host offers only the setup recipes and native integrations actually
implemented for it; published upstream binaries alone do not establish support.
This staging retains the full Windows/macOS/Linux/Android product targets.

## Remote screen

Remote screen is part of the existing Broomm application. Home places a labeled
**Remote screen** shortcut immediately after **Emulator Settings**. The screen
offers **Use this device as a host** and **Use this device as a remote screen**.
The first host milestone supports macOS with melonDS and Azahar. The next
milestone adds Cemu/Wii U on macOS, Linux x64 and Windows x64, plus best-effort
Linux X11/XWayland hosting for melonDS and Azahar. Windows starts with Cemu;
other Windows managed emulator runtimes remain later work. Android hosting is deferred. The connection
protocol and remote screen UI are shared across Android, macOS, Linux and Windows.

The desktop host server starts when Broomm opens and remains available through
server/profile selection, Home and gameplay. **Use this device as a host**
displays its local addresses, listening port, connection code and instructions.
The remote screen role offers discovered LAN hosts, manual address and code
entry, and the most recently connected hosts. Persist successful connections
on the client and order them by last successful connection. Remote screen is
also reachable from onboarding for devices that only act as a client.

After connecting, forward controller input to the host's Broomm navigation and
show **Waiting for a compatible emulator to be launched.** A supported game
launch prepares the main display on the computer and streams the secondary
window to the client. Controller assignments use the existing pairing flow.
Deliver gameplay input inside the emulator process using Broomm's native bridge.
Keep the host as the owner of emulator supervision, profiles and saved progress.
Clear remote input on disconnection, loss of client focus or expired samples,
and let the existing pairing and pause flow handle a lost assigned controller.

The first preview permits one remote screen and one source controller per host.
Connect before launching the game to prepare its separate windows. Restore the
previous layout after confirmed emulator exit, retaining a recovery journal
across interruption. Capture uses the verified child process and its secondary
window. macOS Screen Recording permission is required for video. The initial
LAN transport uses a connection code and bounded messages with an explicit
unencrypted-connection notice. Fit the remote image to the largest available
area while preserving its aspect ratio and space for connection controls.
Preserve image detail when expanding the secondary screen on a large client
display, and aim for a smooth, consistent frame cadence. Image sharpness and
frame rate need their own verification; input/video latency is a separate check.
Forward a single touch/drag/release to melonDS's secondary touch screen without
moving the host pointer or creating an OS input device. Reject letterbox presses
and clear held touch on focus loss, pause, disconnect and expiry. In remote
melonDS sessions, maximize both windows without fullscreen, raise the primary
above the secondary when play begins, and crop the stream to the game area.
Restore temporary geometry and screen preferences after confirmed exit.
Keep video queues bounded and show the newest available frames on a slow client.
Only report active video after a frame arrives. Capture/decoding failures must
be visible while retaining the controller connection. Reassert the primary
window when play resumes or emulator activation raises its secondary.
Wii U uses Cemu's native DSU protocol for one controller. Before game launch,
offer illustrated GamePad and Wii U Pro Controller choices with a live tester.
Start with GamePad selected. Forward buttons, sticks and triggers for both
and single touch for GamePad only. Preserve the controller type when changing
the physical source during play. Avoid OS virtual controllers. Start with
WUA archives and decrypted code/*.rpx games. Resolve the native base-title ID
before selecting any save. Keep account 80000001 and title-common ordinary
saves in a stable profile-private MLC across emulator upgrades, excluding other
accounts, titles and console identity files. No save-state support is implied.
On macOS, offer native Apple Silicon and Intel builds of Broomm Cemu.
Default to Metal when no graphics API has been saved on those builds.
Keep Vulkan as the default for previous Cemu 2.6 installations.
Default Cemu TV audio to Cubeb and the macOS default output device. Keep
explicit renderer choices, selected devices, disabled Cubeb output and
volume preferences. When a selected Cubeb TV or GamePad output is unavailable
at game launch, use the Mac’s default output for that session and retain the
preference for the next launch. Keep Metal caches inside the private Cemu profile and
support CoreAudio output without changing system audio settings. Leave
other hosts unchanged.
Cemu's GamePad image is 16:9 / 854×480 for touch, distinct from DS/3DS's 4:3.
Keep the pause and pairing controls visible above suspended gameplay. Report
delayed initialization with a safe cancellation option. A missing renderer
caption alone must never close a game. Restore both windows’ positions, sizes
and remote-only preferences after confirmed exit. Linux native Wayland
capture and Cemu on Linux ARM64 remain unavailable in this milestone.

Azahar touch and forwarded audio remain later capabilities. See the [walkthrough](README.md#remote-screen-preview) and
[design and verification](docs/remote-screen.md).

## Android handoff

Android detects and uses compatible installed emulator apps and can guide users through installing an emulator when absent. It launches the selected emulator with the ROM and the profile's save/save-state inputs through that emulator's supported contract. It does not run the desktop controller join/assignment machinery, inject bridges, render in-game Broomm overlays, or attempt desktop-style sandboxing of the emulator app.

Broomm's Android activity uses immersive fullscreen. It draws into system-bar
space and allows Android to reveal its controls with an edge swipe. Respect
display cutouts and the system keyboard. External emulator windows use their
own settings.

Hardware keyboard/controller input must not add a native border around the
whole Android app. Preserve Broomm's focused-control outlines, navigation and
accessibility in both light and dark system themes.

Ask players to complete each emulator’s first-run setup, then close it.
Before Play and on return from the emulator, continue automatically when
Broomm can establish closure. Otherwise show one **Yes / No** confirmation.
With root access, **Yes** force-stops the selected emulator package, then
continues with launch or save capture after Android accepts the stop. A further
lifecycle observation is optional. Without root access, accept the player's
confirmation that the emulator is closed. **No** returns to Home. After a
declined sync, retain the session and show a warning on that game's sync icon.
Keep save validation and recovery for real transfer or file conflicts.

For Android emulator setup, prepare known shared folders and any importable
firmware before opening the APK installer. Once installation is confirmed,
offer to open the emulator with instructions for its own first-run choices.
Automatically connect initialized storage when Broomm can verify the emulator's
settings and access the folder through its root helper or a prior grant. Use
Android's folder picker when a compatible access route requires it. Preserve
existing emulator folder choices and verify the initialized storage before
marking setup ready. PPSSPP's reviewed private route still uses App Private Data.
ARMSX2's shared first-run flow prepares the PS2 BIOS from the active RomM
profile for import in the emulator's wizard.

Use the installed emulator's ordinary Android behavior. Game selection, local progress, and RomM sync remain Broomm responsibilities, but private save-folder access and launch parameters must be verified per emulator. Where Android cannot redirect or access saves/states, show the precise limitation rather than claim a successful handoff or overwrite another profile's progress. This platform-specific scope is an explicit exception to desktop configuration isolation.

For Citra MMJ, assume shared `citra-emu` storage and request a persistent folder grant. Warn that private `Android/data` / Storage Access builds are unsupported, and reject a folder outside this shared-root contract. Keep profile progress separately in Broomm, copy the active game's saves into MMJ's required paths only while it is closed, and preserve/restore existing standalone MMJ progress. Do not assume that selecting a folder proves MMJ is configured to consume it. An interrupted or uncertain swap must retain recovery copies and offer an explicit way to finish without overwriting the shared folder.

Installation uses user-confirmed app/store or APK installer actions and subsequent package inspection; opening an installer is not confirmation of installation. Data-folder grants retain profile identity. Use the same closure confirmation when resuming an interrupted session. Retain interrupted-session recovery and never silently apply desktop installers on Android. The [Android audit](docs/android-emulators.md) records the current partial implementation. Ordinary cloud saves, local state handling and update/DLC parity remain product requirements.

When the player chooses Install or Install APK, check Broomm's Android APK-install
permission before downloading or picking a file. If missing, open Broomm's
**Allow from this source** settings and continue the chosen action after fresh
permission readback on return. Denial or an interrupted request must explain how
to retry without claiming an installation or creating a pending default.
Do not repeat the permission request while the grant remains valid. Store-only
actions need no APK permission. Installed-emulator status and install permission
are separate observations; a permission failure must not report an app absent.

For the implemented Android APK/connected-folder milestone, Install downloads the official compatible APK
and opens Android's confirmation flow, with store-only/paid exceptions explained.
Detect ARMSX2 stable `com.armsx2` and nightly `com.armsx2.nightly`, preferring
enabled stable when both exist. Connect a stable emulator/package folder once
for all Broomm profiles; keep per-profile/game progress privately and preserve
standalone saves through journaled swaps. On return, show **Finished? Sync
progress** when native exit proof is unavailable, and explain that the player
must save and close the emulator first. Shared-folder play without an authorized
root connection uses explicit closure confirmation. Broomm's transfer and
session locks still apply. Additional BIOS/firmware and new content installers
are later work. No additional Wii update support is
required for the owner's library; preserve existing desktop WAD/DLC behavior.

The owner selected a **root-backed Android route** as the next milestone on
2026-11-05. Add an explicit, optional access mode for an already rooted device
to reach the selected external emulator's verified save locations. Keep the
existing shared-folder/provider route available. Root access does not imply a
particular root manager, dependency, device compatibility or completed feature.
Do not root a device or change its system security configuration as setup.

Install the regular official RetroArch APK. When its bundled frontend resources
need initialization, guide the player through RetroArch's standard first open
before starting a rooted game session. Preserve existing RetroArch settings
and leave APK installation and permission prompts with Android.

Keep package/Android-user identity, native console identities and each RomM
profile's progress separate. Restrict privileged operations to resolved,
emulator-specific data boundaries; preserve existing standalone progress and
native file ownership, permissions and labels. Keep synchronization decisions,
transactions and recovery in Dart behind a narrow Android access adapter.
For supported rooted RetroArch routes, start from **Play** when a privileged check
verifies RetroArch is closed. On return, sync automatically after matching a
normal exit to the launched emulator process and verifying its writer is gone.
Use the same exit evidence for standalone apps when an authorized root
connection and the launched process generation are available. Activity closure
or disappearance from Recents alone does not establish writer absence.
A running emulator blocks save changes. Keep manual recovery when the exit is
uncertain or interrupted. Root does not extend Android into the desktop
controller/injection/overlay scope. See the
[next Android milestone](docs/android-installation-and-saves.md#next-milestone-root-backed-storage-access).

The next standalone route is PPSSPP for PSP. Complete its private save/state,
settings, recovery and two-account acceptance before moving to another emulator
or merging its milestone PR. Isolate the entire writable memory stick per
server/profile, including native undo and console identity, while keeping game
cloud exports scoped to native savedata and retaining compatible states locally. Preserve the
original standalone selection and data; use supported native first-run and Exit
behavior. Record exact reviewed APK/ABI and native device acceptance separately.

Rooted PlayStation uses DuckStation with profile/game-private whole memory
cards, exact-build/media-compatible states and private preferences. Preserve
the original standalone configuration through a durable loan, and never assign
standalone saves to a game by title. A cached process alone cannot establish
completed writers or persisted settings. Verify native teardown, pending saves
and a completed settings callback before removing its idle cache; keep recovery
when those observations are unavailable. Retain full private backups across
external-app removal and reinstall, with ordinary BIOS provisioning from RomM.

After the first requested root save action, reuse that connection for the
Broomm activity, including while the player is in the emulator. Release it
when the activity closes. Keep root requests tied to user actions and preserve
recovery if the connection is lost.

Keep Android emulator cards compact with the desktop actions **Set up**,
**Verify setup**, **Open emulator**, **Set as default** and **Remove**. Setup
owns installation, first-open guidance and save access. On supported rooted
RetroArch routes it requests root and provisions the selected platform's core automatically.
Reviewed rooted standalone routes also obtain private save access within Setup;
other routes request their Android folder grant there. Select a default
only after setup is complete. Removal asks Android to uninstall the selected
external app and clears its Broomm connections/defaults after verified absence.
Explain that uninstall deletes the external app's private settings, cores and
standalone saves. Keep Broomm's saved progress, recovery data and game downloads.
Interrupted removals remain retryable.

Keep setup instructions in the dialogs. Provide one read-only root inspection action in Emulator Settings
with an installed-app picker when needed. Keep per-platform root and shared RetroArch
folder connections independently so configuring one leaves other systems'
save access available.

The first device acceptance target is the owner's **Thor running Android**, with
**Game Boy Advance through RetroArch/mGBA**. Offer an explicit read-only root
inspection in Emulator Settings before any root save connection. Report package,
Android-user and directory identity without treating successful inspection as
save readiness. Verify the installed frontend/core and actual save paths on
that device before implementing privileged save publication.

Android RetroArch setup must eventually download and install the selected
platform's core from inside Broomm, reusing the frontend and retaining other
cores and progress. The owner reaffirmed this requirement during the Thor GBA
validation. Manually downloading mGBA in RetroArch is a temporary acceptance-test
prerequisite, not the finished setup experience. Keep downloads part of explicit
setup; this does not authorize unattended core updates.

After GBA/mGBA and SNES/Snes9x acceptance, expand rooted Android support to every
selected RetroArch core. Preserve the existing ordinary-save contracts and
account boundaries; include build-matched states for state-only cores. Add the
concrete firmware, content and native-file handling each core needs. Another
core's validation does not establish that core's behavior. The owner authorizes
Thor checks with both saved accounts and one installed RomM game per platform.
Record implementation and native acceptance separately.

## Progress across devices

Saved profiles can be explicitly selected after an offline restart when their
bound reusable sign-in can be read. Retain the last confirmed per-account game
access decisions; a known denial or rejected sign-in is never converted into
offline authorization. Missing, locked or corrupt credentials remain actionable
failures. Reconnect and verify the same account before resuming its queued sync.

Broomm synchronizes in-game saves with the active profile's RomM account.
Pull current saves before starting a connected session, preserve local changes,
and upload completed saves when it is safe to do so. Failed transfers stay
visible and retryable. Save states and thumbnails stay in their local,
build-specific groups. A session that only creates states creates no RomM save
version. Previously uploaded state assets and historical versions are retained.

Maintain a `BROOMM` save slot per game and RomM account in Broomm's emulator namespace. Append versions named `Broomm [yyyy-mm-dd_hh-mm-ss]` with the correct native extension: ordinary DS saves remain raw `.sav`, SNES SRAM remains `.srm`, and directory/multifile exports use `.zip`. Let RomM assign the timestamp before the extension, following its autosave format. Automatically synchronize only the latest version in this slot; preserve earlier versions and unrelated slots. New writes must not overwrite the old unslotted `broomm` asset; it may be read once for migration when no BROOMM history exists.

The game's Select/Options menu provides **Use existing save file**, which lists account-owned RomM saves newest first by last modification and explicitly copies the selected save into local working progress and a new BROOMM version while leaving its source unchanged. **Backup savefile** explicitly creates an independent remote save under a user-supplied name with the appropriate extension without replacing an existing filename. Backups never become automatic synchronization targets. Imports, backups and retries use ordinary saves only. An older mixed save bundle can supply its validated in-game save without restoring the bundled states. Native `.sav` files carry their original bytes.

Offline play retains progress locally. When the originating server/account is active and connectivity returns, compare the remote save's hash with the last acknowledged common baseline. If the remote hash still matches that baseline, upload the new local progress without a conflict prompt. If local and remote have both changed and differ, notify the user and let them choose which to keep, preserving both until resolution succeeds. Equal local/remote content needs no prompt; a remote-only change can be downloaded safely.

A lost network connection, revoked login, app crash, or interrupted transfer must not discard progress. Show whether progress is synchronized, local-only, pending, conflicted, or incompatible with the chosen emulator. Unknown remote state is not a hash mismatch and does not authorize overwriting either copy.

Do not checksum ROM contents during launch or ordinary cloud-save discovery. Use the installed game's server/ROM/file identity and publication receipt, plus emulator-confirmed native title identity where needed. Installation/download verification is a separate operation; save-content hashes still establish synchronization and conflicts.

Launch preparation must remain cancellable. Quit must acknowledge the request promptly, show the phase being stopped and offer a visible way to leave if graceful shutdown stalls. Retain unfinished progress and recovery records. A surviving emulator must keep writer exclusion until its exit is confirmed; any force-quit recovery action requires explicit confirmation and verified process identity, never a PID alone or deletion of a live lock.

Initialize cloud synchronization automatically after installation and profile activation, including existing installed games without a first-sync record. Verify the current account's managed remote history before acknowledging an empty save. Restore existing BROOMM progress automatically when the device has no progress, and retain the normal conflict rules when both sides have progress. A missing emulator or an unresolved native save identity can defer initialization until the adapter is ready; it must never produce a false successful sync. Do not require the user to open a cloud menu or create a dummy remote save to initialize an empty game.

When expected working files are missing, offer the current profile's verified
local recovery copy during launch or an explicit save check. Restoring it
requires confirmation and an empty destination. Keep normal cloud conflict
checks after restoring the working copy.

Each Home game tile has a top-right cloud-status badge for the active profile: green cloud/check for the last confirmed sync, amber cloud/sync while waiting to sync, and red cloud/off when attention is needed (including conflicts or damaged/interrupted recovery). A badge is a cached observation of durable sync state, not a claim of continuous remote freshness. Tooltips and accessible labels explain its state. Badge rendering must not prepare emulators or scan save payloads.

Local save states depend on the emulator, core, build, game revision, and
sometimes host architecture. Preserve existing local state files and recovery
data across cloud operations and explain emulator-specific limits.

## In-game settings ambition

Investigate a controller-operated Broomm menu accessible while playing, especially for emulators without a suitable full-screen settings experience. Desired actions include controller setup and render-resolution changes, alongside Broomm session/settings actions.

Use tight, emulator-specific integration and prefer DLL/shared-library injection and similar external techniques over modifying or forking emulators. Working controller injection, overlay rendering, and settings control must each be proven for the selected builds. Android is excluded from this work.

Broomm knows which supported settings require restart. It tells the user when a changed setting requires restart and applies the appropriate behavior; live changes do not receive a generic restart warning. Unknown behavior is an unfinished integration to investigate, not a reason to warn indiscriminately. Some controls may be unavailable until their adapter is complete; opening a native UI is a fallback where useful, not the intended replacement for the unified menu.

## Related applications and shared contracts

The native Nintendo Switch companion is maintained separately in [broomm-nsw](../broomm-nsw/PROJECT.md). Its requirements, implementation, dependencies and console-specific decisions belong there. General Broomm decisions and the Flutter application's implementation remain in this project, including Switch emulation. The applications share the RomM account-isolation, native-save archive and version/conflict contracts documented here; changes to those shared contracts must remain compatible across clients. The companion does not change the Flutter application's platform scope or Dart workflow requirement.

## Later scope

- **Computer games:** later support RomM's PC-game content, including native execution and appropriate compatibility tools. Windows games on Linux should select a compatible Proton-based route automatically, with explicit overrides and honest per-title compatibility status.
- **RetroAchievements:** feasible integration direction, deferred. No achievement login, unlocking engine, or achievement overlay is required for the initial release.

The initial implementation focuses on emulated games. Desktop overlay research can proceed as a bounded experiment without making it a prerequisite for every launch. PGCS's cartridge management, Steam shortcut synchronization, daemon, and historical emulator queue are outside Broomm's product requirements.

## Implementation and development constraints

GitHub builds/releases follow the owner's Teddy reference: `version.txt` selects
major/minor, successful `main`/`develop` publication automatically advances stable
patch / release-candidate tags, and PRs build without publishing. Keep the same
five package targets (macOS universal, Windows x64, Linux x64/ARM64, Android
universal). Build coverage does not replace native emulator acceptance. See the
[release contract and repository setup](docs/github-releases.md).

Application workflows live in Dart within the Flutter application. Do not import PGCS code or introduce Go code/helpers. PGCS is a reference for engineering practices, emulator knowledge, manifests, and behavior. Optional injection bridges may be implemented in C and bundled as precompiled, host/architecture-specific libraries after validation.

Devbox manages project dependencies. Pre-provisioned Xcode/Apple SDK and Windows C++/Windows SDK build hosts are approved; this does not authorize installing new OS dependencies as part of project bootstrap.
