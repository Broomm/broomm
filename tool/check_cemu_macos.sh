#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
stage=$(mktemp -d "$PWD/build/cemu-macos.XXXXXX")
trap 'rm -rf "$stage"' EXIT
flags=(-std=c11 -Wall -Wextra -Werror -g -framework AudioToolbox)
if [[ "${1:-}" == --sanitize ]]; then
  flags+=(-fsanitize=address,undefined -fno-omit-frame-pointer)
fi
xcrun clang "${flags[@]}" -dynamiclib native/cemu_macos.c -o "$stage/bridge.dylib"
xcrun clang "${flags[@]}" tool/fixtures/cemu_macos_test.c -o "$stage/test"
BROOMM_CEMU_ROOT="$stage/private profile" DYLD_INSERT_LIBRARIES="$stage/bridge.dylib" "$stage/test"
