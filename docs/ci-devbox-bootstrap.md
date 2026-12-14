# Pinned CI Devbox bootstrap

## Kotlin plugin repository correction — 2026-11-19

The [previous main release run](https://github.com/Broomm/broomm/actions/runs/44439231848)
passed the desktop builds and checks but failed Android plugin initialization:
Flutter's included Gradle build could not find Kotlin 2.2.21 POMs through the
plugin portal. Those exact artifacts are present on Maven Central; its portal
redirect subsequently recovered. This failure occurred before app compilation.

The existing private CI init script now supplies a direct, Kotlin-group-only
Maven Central repository to plugin management in each build, including Flutter's
included build. The plugin portal remains available for plugin markers. The
previous compiler-JAR routing and all SDK, Gradle and Kotlin pins are unchanged.
This follows Gradle's separate [plugin repository configuration](https://docs.gradle.org/9.3.1/userguide/plugins_intermediate.html#sec:plugin_repositories),
rather than changing the read-only Flutter SDK or workstation Gradle settings.
The script is still created only in the disposable runner's private Gradle home;
runner disposal removes it. Local Gradle 9.3.1 fixtures passed for the root and
included builds under all three repository modes. Hosted Android packaging
remains the integration check for the next release run.

## Existing bootstrap

The existing workflows use Devbox 0.18.4 through the pinned Jetify action.
On 2026-11-08, multiple clean runners failed before compilation when its
launcher downloaded the versioned binary through GitHub's browser asset URL.
One earlier Android attempt separately failed downloading Gradle with HTTP 504.
Those original failures remain recorded; neither is an application test result.

`tool/ci/seed_devbox.py` downloads the same official Devbox release through
GitHub's release-asset API before the existing action. The short-lived job token
is sent only to the API; storage redirects receive no authorization header.
The script accepts one bounded ordinary binary, checks both archive and binary
SHA-256/length, and exclusively publishes it into the versioned runner cache.
It refuses foreign cache entries and simultaneous preparation, retaining them.
The existing action still configures Nix, verifies the selected version and
checks the supplied binary checksum. No SDK or license is installed by this
step, and no tool version, application dependency or runtime payload changes.

The four Linux/macOS architecture pins, exact source commit and Apache-2.0
license provenance are in `tool/ci/devbox-0.18.4.json`. All four official archives
were downloaded and independently inspected on the development host; this does
not establish execution on the other architectures. Windows keeps its existing
Flutter action and pre-provisioned native toolchain.

For local regression checks, run from the repository:

```sh
devbox run -- devbox --config tool/android run -- bash -c 'cd ../.. && python3 -m unittest discover -s tool/ci -p "test_seed_*.py" -v'
devbox run --config tool/ci/lint check
```

The three cases exercise credential stripping/redirect rejection, verified
offline replay/foreign-cache preservation, and unsafe archives/held OS locks.
They use temporary fixtures and remove them automatically. CI runs these
independently on Linux and macOS before bootstrap. The seed entry point requires
GitHub Actions, its ephemeral token and `GITHUB_OUTPUT`; it is not a workstation
installation command. Its only persistent output is the disposable runner's
`~/.cache/devbox/bin/0.18.4_<platform>/devbox`, which the existing action then moves
to its normal runner executable location. Runner disposal is the cleanup.

Hosted run 42471848973 passed this Devbox preparation, all platform checks,
macOS native tests and four desktop packages. The independent Mesen run passed
all four ABIs. Android then hit the separate Gradle browser-download HTTP 504.

## Unchanged Gradle distribution

`tool/ci/seed_gradle.py` seeds the existing wrapper's exact 9.3.1 complete ZIP
through the same official release-asset API route. The 234,893,460-byte archive's
SHA-256 matches [Gradle's published checksum](https://gradle.org/release-checksums/).
No wrapper, version or distribution URL changes. The seed writes only beneath
the already private `.tool-cache/android/gradle/wrapper/dists` cache, respects
the wrapper's actual Java file lock, verifies the complete ZIP and publishes it
exclusively. The wrapper owns subsequent extraction. Foreign/partial data is
retained with a visible failure; bounded download failures remove only the seed's
own temporary file. No SDK installation or license acceptance is involved.

Three additional regression cases exercise exact/offline cache replay, corrupt
or partial inputs and preservation, and a separate Java process using the actual
Flutter-supplied wrapper's cache path and `FileChannel` lock. Together, all six tests
pass locally. CI runs Devbox cases before bootstrap and Gradle cases after the pinned Flutter environment is available on Linux and macOS. Its pre-provisioned Java/Python
are bootstrap prerequisites, while application compilation stays in Devbox.
The Gradle seed entry point is CI-only and receives the job token for that step.
Temporary test directories clean themselves up; CI cache cleanup is runner
disposal. Hosted application run [42473079266](https://github.com/Broomm/broomm/actions/runs/42473079266) subsequently passed every check and all five target packages, including Android. Independent Mesen run 42473079283 passed all four ABIs. The earlier failed runs remain recorded.
The actual Flutter-supplied wrapper also extracted the real verified ZIP and reported
Gradle 9.3.1 offline on macOS through Devbox's Java, without a download, SDK build
or license request. Its disposable distribution cache was removed afterward.

The first hosted regression incorrectly expected the ignored generated project
wrapper JAR in a clean checkout. That failure is retained. The corrected check
resolves and hashes the wrapper supplied by the pinned Flutter SDK; Gradle
checks run after that environment is prepared, while Devbox checks still run
before bootstrap. All six corrected local checks and workflow lint pass.

## Windows Flutter extraction — 2026-12-14

[Run 49335111829](https://github.com/Broomm/broomm/actions/runs/49335111829)
failed on Windows 2025 with Git for Windows 2.56.1. The Flutter setup script
called a missing `unzip` and exited 127 before Dart was available. Both Windows
jobs now pin the [upstream ZIP fallback](https://github.com/subosito/flutter-action/commit/65e5822761c45b7f5db6a348c78e39e77e3ff2dc)
which uses the Windows system `tar.exe` when needed. The Flutter version still
comes from Devbox and the SDK and pub cache remain workspace-local.

## Android Kotlin plugin downloads — 2026-12-14

[Android job 151817316143](https://github.com/Broomm/broomm/actions/runs/49335634924/job/151817316143)
received HTTP 429 twice from repo1 for the Kotlin Gradle plugin 2.2.20 POM.
Resolve Kotlin plugin dependencies directly from `repo.maven.apache.org`.
Both Maven Central endpoints served the same POM locally with SHA-256
`b9c3fd2ebd5484d60c5fe0db7aa10878303eeddfc93f942f735c07ba998187cc`.
Keep the separate repo1 route for the two large compiler JARs, which had
previously failed through the primary host. No dependency versions changed.

The [main release job](https://github.com/Broomm/broomm/actions/runs/49346590684/job/151856721808)
subsequently received HTTP 429 from the primary hostname for the same POM.
The CI plugin repository now uses [Google's Maven Central mirror](https://docs.cloud.google.com/docs/buildpacks/java#google_cloud_hosted_maven_central_mirror)
for `org.jetbrains.kotlin`. The plugin 2.2.20 and stdlib 2.2.21 POMs matched
the primary repository byte for byte. Compiler routing and dependency pins
remain unchanged.

[Run 49347949489](https://github.com/Broomm/broomm/actions/runs/49347949489)
then hit the same limit for `org.jetbrains:annotations:13.0` through the
plugin portal. The private CI init script now routes Maven Central URLs
through the same mirror for plugin, buildscript and project dependencies,
including Flutter's included build. Google Maven, JitPack and the Gradle
plugin portal keep their own URLs. Both compiler versions remain pinned by
the builds and are available from the mirror. No workstation settings change.

[Run 49352287607](https://github.com/Broomm/broomm/actions/runs/49352287607)
failed to resolve the Kotlin Android marker in the settings plugins block.
Register the repository listener before settings evaluation so it covers
that block too. Flutter's included build still needs the mirror and portal
for its project plugins when it declares no plugin repositories.

## Mesen build tool dependencies — 2026-12-14

[Run 49337039420](https://github.com/Broomm/broomm/actions/runs/49337039420)
exposed a missing package-resolution step on clean runners. The Dart tool
reuses application code that now reaches Cemu's XML parser. Resolve the
locked packages inside the project Devbox before invoking the build tool.
Local kernel compilation and all three Mesen source and ABI tests passed.
The workflow still checks each of the four native ABIs separately.
