#version 430 compatibility
#define WORLD_OVERWORLD
#if MC_VERSION >= 260100
#include "/program/gbuffer/line_forward.vertex"
#else
#include "/program/gbuffer/simple_opaque.vertex"
#endif // MC_VERSION >= 260100
