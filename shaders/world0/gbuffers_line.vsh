#version 430 compatibility
#define WORLD_OVERWORLD
#define PROGRAM_GBUFFERS_LINE
#define USE_DISCARD
#if MC_VERSION >= 260100
#include "/program/gbuffer/line_forward.vertex"
#else
#include "/program/gbuffer/opaque_gbuffer.vertex"
#endif // MC_VERSION >= 260100
