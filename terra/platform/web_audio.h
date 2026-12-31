#pragma once
// The browser uses the actual songs selected by Terra Vitae's MusicClass.
// Only the small SDL mixer surface the upstream game uses is needed here.
#define _SDL_H
#define _SDL_MIXER_H
enum { SDL_INIT_AUDIO=1, MIX_DEFAULT_FORMAT=1, MIX_INIT_OGG=2,
       MIX_INIT_FLUIDSYNTH=4, MIX_MAX_VOLUME=128 };
struct Mix_Music;
inline int SDL_Init(int) { return 0; }
inline int Mix_Init(int requested) { return requested & MIX_INIT_OGG; }
inline int Mix_OpenAudio(int,int,int,int) { return 0; }
inline void Mix_CloseAudio() {}
inline void Mix_Quit() {}
inline void SDL_Quit() {}
inline const char* SDL_GetError() { return "Audio unavailable"; }
inline const char* Mix_GetError() { return "Song unavailable"; }
Mix_Music* Mix_LoadMUS(const char* path);
int Mix_PlayMusic(Mix_Music* song, int repeat);
int Mix_VolumeMusic(int volume);
void Mix_FreeMusic(Mix_Music* song);
int Mix_HaltMusic();
