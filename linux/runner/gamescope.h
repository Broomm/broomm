#pragma once

#include <cstdlib>
#include <cstring>
#include <initializer_list>
#include <strings.h>

namespace broomm_host {
inline bool gamescope_session() {
  const char* socket = std::getenv("GAMESCOPE_WAYLAND_DISPLAY");
  if (socket && *socket) return true;
  for (const char* key : {"XDG_CURRENT_DESKTOP", "XDG_SESSION_DESKTOP",
                          "DESKTOP_SESSION"}) {
    const char* token = std::getenv(key);
    while (token && *token) {
      const size_t length = std::strcspn(token, ":");
      if (length == sizeof("gamescope") - 1 &&
          strncasecmp(token, "gamescope", length) == 0)
        return true;
      token += length;
      if (*token) ++token;
    }
  }
  return false;
}
}  // namespace broomm_host
