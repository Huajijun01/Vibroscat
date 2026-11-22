#ifndef LIB_ATMOSPHERE_SKY_ENVIRONMENT_GLSL
#define LIB_ATMOSPHERE_SKY_ENVIRONMENT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/skybox_uv.glsl"
#if defined(WORLD_NETHER)
#include "/lib/atmosphere/nether_medium.glsl"
#endif

vec3 SampleSkyEnvironment(vec3 direction_world) {
#if defined(WORLD_NETHER)
    return NetherEnvironmentRadiance(direction_world);
#else
    return textureLod(usam_sky_radiance, SkyRadianceUV(direction_world), 0.0).rgb;
#endif
}

#endif // LIB_ATMOSPHERE_SKY_ENVIRONMENT_GLSL
