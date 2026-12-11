#version 430 compatibility
#define WORLD_OVERWORLD
#define PROGRAM_GBUFFERS_LINE
#if MC_VERSION >= 260100
#include "/program/gbuffer/line_forward.fragment"
#else
#define USE_DISCARD
#include "/program/gbuffer/opaque_gbuffer.fragment"
#endif // MC_VERSION >= 260100
