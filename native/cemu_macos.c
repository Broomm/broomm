// Loaded only by Broomm's private Cemu process. Keep the sandbox unchanged.
#include <AudioToolbox/AudioToolbox.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define INTERPOSE(replacement, original)                                        \
    __attribute__((used, section("__DATA,__interpose"))) static const struct {  \
        const void *new_function, *old_function;                               \
    } hook_##original = {(const void *)(replacement), (const void *)(original)}

// Metal queries Darwin directly, ignoring HOME, TMPDIR and XDG_CACHE_HOME.
// confstr returns the required size including NUL, even for a short buffer.
static size_t cemu_confstr(int name, char *buffer, size_t capacity) {
    if (name != _CS_DARWIN_USER_CACHE_DIR)
        return confstr(name, buffer, capacity);
    const char *root = getenv("BROOMM_CEMU_ROOT");
    if (!root || root[0] != '/')
        return confstr(name, buffer, capacity);
    char path[PATH_MAX];
    int length = snprintf(path, sizeof(path), "%s/cache/", root);
    if (length < 0 || (size_t)length >= sizeof(path))
        return confstr(name, buffer, capacity);
    if (capacity && buffer)
        strlcpy(buffer, path, capacity);
    return (size_t)length + 1;
}
INTERPOSE(cemu_confstr, confstr);

// Cemu 2.6's Cubeb sets the output unit's render capacity to its minimum
// latency (128 frames here). CoreAudio can request larger slices, including
// during sample-rate conversion. Increase capacity, never the device buffer.
static OSStatus cemu_audio_property(AudioUnit unit, AudioUnitPropertyID property,
                                    AudioUnitScope scope, AudioUnitElement element,
                                    const void *data, UInt32 size) {
    const UInt32 capacity = 4096;
    if (property == kAudioUnitProperty_MaximumFramesPerSlice &&
        scope == kAudioUnitScope_Global && element == 0 && data &&
        size == sizeof(UInt32) && getenv("BROOMM_CEMU_ROOT")) {
        UInt32 requested;
        memcpy(&requested, data, sizeof(requested));
        AudioComponentDescription desc;
        AudioComponent component = AudioComponentInstanceGetComponent(unit);
        if (requested > 0 && requested < capacity && component &&
            AudioComponentGetDescription(component, &desc) == noErr &&
            desc.componentType == kAudioUnitType_Output &&
            (desc.componentSubType == kAudioUnitSubType_HALOutput ||
             desc.componentSubType == kAudioUnitSubType_DefaultOutput)) {
            OSStatus status = AudioUnitSetProperty(unit, property, scope, element,
                                                   &capacity, sizeof(capacity));
            if (status == noErr) return status;
        }
    }
    return AudioUnitSetProperty(unit, property, scope, element, data, size);
}
INTERPOSE(cemu_audio_property, AudioUnitSetProperty);
