#include "../../linux/runner/gamescope.h"
#include <cassert>

int main() {
  unsetenv("GAMESCOPE_WAYLAND_DISPLAY");
  unsetenv("XDG_SESSION_DESKTOP");
  unsetenv("DESKTOP_SESSION");
  setenv("SteamAppId", "1234", 1);
  setenv("XDG_CURRENT_DESKTOP", "KDE:gamescope-tools", 1);
  assert(!broomm_host::gamescope_session());
  setenv("XDG_CURRENT_DESKTOP", "Steam:Gamescope:KDE", 1);
  assert(broomm_host::gamescope_session());
  unsetenv("XDG_CURRENT_DESKTOP");
  setenv("GAMESCOPE_WAYLAND_DISPLAY", "gamescope-0", 1);
  assert(broomm_host::gamescope_session());
  setenv("GAMESCOPE_WAYLAND_DISPLAY", "", 1);
  assert(!broomm_host::gamescope_session());
  setenv("XDG_SESSION_DESKTOP", "gamescope", 1);
  assert(broomm_host::gamescope_session());
}
