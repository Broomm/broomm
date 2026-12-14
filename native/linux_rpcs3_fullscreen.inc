// RPCS3's rendering surface is a QWindow separate from its library widget.
// Only the Qt UI thread calls this, once gameplay has been released.
static void rpcs_start_fullscreen(void) {
    static bool finished;
    static time_t deadline;
    if (finished) return;
    const char *requested = getenv("BROOMM_START_FULLSCREEN");
    if (!requested || strcmp(requested, "1")) {
        finished = true;
        return;
    }
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    if (!deadline) deadline = now.tv_sec + 5;
    if (now.tv_sec >= deadline) {
        finished = true;
        record("RPCS3 fullscreen unavailable: no visible game frame");
        return;
    }
    struct QtArray (*windows)(void) = dlsym(RTLD_DEFAULT, "_ZN15QGuiApplication15topLevelWindowsEv");
    bool (*visible)(const void *) = dlsym(RTLD_DEFAULT, "_ZNK7QWindow9isVisibleEv");
    void (*fullscreen)(void *) = dlsym(RTLD_DEFAULT, "_ZN7QWindow14showFullScreenEv");
    if (!windows || !visible || !fullscreen) {
        finished = true;
        record("RPCS3 fullscreen unavailable: missing Qt window API");
        return;
    }
    struct QtArray list = windows();
    if (list.size > 0 && list.size < 256) {
        for (long i = 0; i < list.size; ++i) {
            void *window = list.data[i];
            const char *name = qt_class(window);
            if ((!strcmp(name, "gs_frame") || !strcmp(name, "gl_gs_frame")) && visible(window)) {
                finished = true;
                fullscreen(window);
                record("RPCS3 requested fullscreen on game frame");
                break;
            }
        }
    }
    qt_release(list.allocation, sizeof(void *), _Alignof(void *));
}
