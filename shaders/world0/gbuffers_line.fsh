#version 430 compatibility
#define WORLD_OVERWORLD
#if MC_VERSION >= 260100
#include "/program/gbuffer/line_forward.fragment"
#else
#include "/program/gbuffer/simple_opaque.fragment"
#endif // MC_VERSION >= 260100
