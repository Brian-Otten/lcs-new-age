// The supplied Ogg recordings are streamed by the host, never synthesized.
// Preserve MusicClass's choice, volume and looping behavior.
#include "web_audio.h"
#include <emscripten.h>
#include <string>

struct Mix_Music { std::string filename; };

EM_JS(void, host_music, (const char* path), {
    Module.tv.music(path ? UTF8ToString(path) : null);
});
EM_JS(void, host_volume, (int volume), {
    Module.tv.volume(volume / 128);
});

Mix_Music* Mix_LoadMUS(const char* path) {
    return path && *path ? new Mix_Music{path} : nullptr;
}
int Mix_PlayMusic(Mix_Music* song, int) {
    if (!song) return -1;
    host_music(song->filename.c_str());
    return 0;
}
int Mix_HaltMusic() { host_music(nullptr); return 0; }
int Mix_VolumeMusic(int volume) { host_volume(volume); return volume; }
void Mix_FreeMusic(Mix_Music* song) { delete song; }
