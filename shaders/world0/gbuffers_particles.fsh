#version 430 compatibility
#define WORLD_OVERWORLD
#define PROGRAM_GBUFFERS_PARTICLES
#include "/lib/contract/settings.glsl"
#ifdef PARTICLE_FORWARD
#include "/program/gbuffer/particles_forward.fragment"
#else
#define USE_DISCARD
#include "/program/gbuffer/particle_opaque.fragment"
#endif // PARTICLE_FORWARD
