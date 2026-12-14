#define _POSIX_C_SOURCE 200809L
#include <assert.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

struct QtArray { void *allocation; void **data; long size; };
static void *frames[] = {"main_window", "gs_frame"};
static bool ready;
static int requests, releases;
static struct QtArray windows(void) { return (struct QtArray){frames, frames, 2}; }
static bool visible(const void *w) { return w == frames[0] || ready; }
static void fullscreen(void *w) { assert(w == frames[1]); ++requests; }
static const char *qt_class(void *w) { return w; }
static void qt_release(void *list, size_t size, size_t alignment) {
    assert(list == frames && size == sizeof(void *) && alignment == _Alignof(void *));
    ++releases;
}
static void *resolve(const char *name) {
    if (strstr(name, "topLevelWindows")) return windows;
    if (strstr(name, "isVisible")) return visible;
    if (strstr(name, "showFullScreen")) return fullscreen;
    return NULL;
}
#define dlsym(scope, name) resolve(name)
#define record(message) ((void)0)
#include "../../native/linux_rpcs3_fullscreen.inc"

int main(int argc, char **argv) {
    assert(argc == 2);
    setenv("BROOMM_START_FULLSCREEN", argv[1], 1);
    rpcs_start_fullscreen();
    assert(requests == 0);
    ready = true;
    rpcs_start_fullscreen();
    rpcs_start_fullscreen();
    assert(requests == atoi(argv[1]));
    assert(releases == 2 * requests);
}
