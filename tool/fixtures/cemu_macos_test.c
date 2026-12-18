// Run in a disposable process with the same interpositions as private Cemu.
#include <AudioToolbox/AudioToolbox.h>
#include <assert.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static void check_cache(const char *root) {
    char path[PATH_MAX], expected[PATH_MAX], prefix[5];
    int n = snprintf(expected, sizeof(expected), "%s/cache/", root);
    assert(n > 0 && (size_t)n < sizeof(expected));
    size_t size = confstr(_CS_DARWIN_USER_CACHE_DIR, NULL, 0);
    assert(size == (size_t)n + 1);
    assert(confstr(_CS_DARWIN_USER_CACHE_DIR, prefix, sizeof(prefix)) == size);
    assert(!memcmp(prefix, expected, sizeof(prefix)-1) && prefix[4] == 0);
    assert(confstr(_CS_DARWIN_USER_CACHE_DIR, path, sizeof(path)) == size);
    assert(!strcmp(path, expected));
    assert(confstr(_CS_DARWIN_USER_TEMP_DIR, path, sizeof(path)) > 0);
    assert(strcmp(path, expected));
}

static void check_capacity(OSType subtype, UInt32 requested, UInt32 minimum) {
    AudioComponentDescription desc = {
        .componentType = kAudioUnitType_Output,
        .componentSubType = subtype,
        .componentManufacturer = kAudioUnitManufacturer_Apple
    };
    AudioComponent component = AudioComponentFindNext(NULL, &desc);
    AudioUnit unit = NULL;
    assert(component && AudioComponentInstanceNew(component, &unit) == noErr);
    assert(AudioUnitSetProperty(unit, kAudioUnitProperty_MaximumFramesPerSlice,
        kAudioUnitScope_Global, 0, &requested, sizeof(requested)) == noErr);
    UInt32 actual = 0, size = sizeof(actual);
    assert(AudioUnitGetProperty(unit, kAudioUnitProperty_MaximumFramesPerSlice,
        kAudioUnitScope_Global, 0, &actual, &size) == noErr);
    assert(actual >= minimum);
    if (minimum == requested) assert(actual == requested);
    assert(AudioComponentInstanceDispose(unit) == noErr);
}

int main(void) {
    const char *root = getenv("BROOMM_CEMU_ROOT");
    assert(root);
    check_cache(root);
    check_capacity(kAudioUnitSubType_DefaultOutput, 128, 256);
    check_capacity(kAudioUnitSubType_HALOutput, 128, 256);
    check_capacity(kAudioUnitSubType_DefaultOutput, 8192, 8192);
    check_capacity(kAudioUnitSubType_GenericOutput, 128, 128);
    puts("Cemu private cache and audio capacity checks passed.");
    return 0;
}
