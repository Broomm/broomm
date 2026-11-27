#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
test "$(uname -s)" = Linux
broomm_compiler="${BROOMM_LINUX_CXX:-/usr/bin/clang++-18}"
broomm_fixture="$(mktemp -d "${TMPDIR:-/tmp}/broomm-kernel-test.XXXXXX")"
trap 'rm -rf -- "$broomm_fixture"' EXIT
broomm_flags=()
if [[ -n "${BROOMM_NATIVE_SANITIZERS:-}" ]]; then
  broomm_flags=('-fsanitize=address,undefined' -fno-omit-frame-pointer)
fi
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_compiler" -std=c++14 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" \
  tool/fixtures/linux_kernel_test.cc -o "$broomm_fixture/check"
"$broomm_fixture/check" "$broomm_fixture"

# Exercise the shipped process supervisor independently of the kernel adapter.
broomm_c_compiler="${BROOMM_LINUX_CC:-/usr/bin/clang-18}"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_c_compiler" -std=c11 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" native/linux_process.c -o "$broomm_fixture/native-run"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_compiler" -std=c++14 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" tool/fixtures/linux_process_test.cc -o "$broomm_fixture/process-check"
mkdir "$broomm_fixture/process-data"
"$broomm_fixture/process-check" "$broomm_fixture/native-run" "$broomm_fixture/process-check" "$broomm_fixture/process-data"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_c_compiler" -std=c11 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" -pthread tool/fixtures/linux_control_test.c -ldl -o "$broomm_fixture/control-check"
"$broomm_fixture/control-check"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_c_compiler" -std=c11 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" tool/fixtures/rpcs3_fullscreen_test.c -o "$broomm_fixture/fullscreen-check"
"$broomm_fixture/fullscreen-check" 1
"$broomm_fixture/fullscreen-check" 0

# The Linux credential store uses the runner's existing GIO dependency.
read -r -a broomm_gio_cflags <<< "$(pkg-config --cflags gio-2.0)"
read -r -a broomm_gio_libs <<< "$(pkg-config --libs gio-2.0)"
"$broomm_compiler" -std=c++14 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" "${broomm_gio_cflags[@]}" tool/fixtures/linux_credentials_test.cc \
  "${broomm_gio_libs[@]}" -o "$broomm_fixture/credentials-check"
mkdir "$broomm_fixture/credentials-data"
"$broomm_fixture/credentials-check" "$broomm_fixture/credentials-data" write
"$broomm_fixture/credentials-check" "$broomm_fixture/credentials-data" restore

# Cemu writer admission uses the same shipped guard in regular and sanitizer
# jobs. A controlled native entry point does not stand in for gameplay.
mkdir "$broomm_fixture/cemu-profile"
read -r -a broomm_cemu_x11_flags <<< "$(pkg-config --cflags --libs x11)"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_c_compiler" -std=c11 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" -fPIC -shared -pthread native/cemu_guard_posix.c native/cemu_window_linux.c \
  "${broomm_cemu_x11_flags[@]}" -ldl -o "$broomm_fixture/cemu-guard.so"
env -u LIBRARY_PATH -u LD_LIBRARY_PATH "$broomm_c_compiler" -std=c11 -Wall -Wextra -Werror \
  "${broomm_flags[@]}" -rdynamic tool/fixtures/cemu_posix_test.c -ldl -o "$broomm_fixture/cemu-check"
"$broomm_fixture/cemu-check" "$broomm_fixture/cemu-check" "$broomm_fixture/cemu-guard.so" "$broomm_fixture/cemu-profile"
