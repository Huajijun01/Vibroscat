#version 430 compatibility
#define WORLD_OVERWORLD
#include "/lib/contract/settings.glsl"
#ifdef PARTICLE_FORWARD
#include "/program/gbuffer/particles_forward.vertex"
#else
#include "/program/gbuffer/particle_opaque.vertex"
#endif // PARTICLE_FORWARD
