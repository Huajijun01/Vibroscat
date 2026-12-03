#ifndef LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL
#define LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/lut/skybox_uv.glsl"
#if defined(WORLD_NETHER)
#include "/lib/atmosphere/sky/nether_environment.glsl"
#endif // defined(WORLD_NETHER)
#include "/lib/lighting/lights/lightmap.glsl"

vec3 SampleSkyEnvironment(vec3 direction_world) {
#if defined(WORLD_NETHER)
    return NetherEnvironmentBaseRadiance();
#else
    return textureLod(usam_sky_radiance, SkyRadianceUV(direction_world), 0.0).rgb;
#endif // defined(WORLD_NETHER)
}

// direction_world is a unit world-space vector. Returns scene Rec.2020 radiance
// attenuated by the sky lightmap. The Nether uses its analytic environment;
// other dimensions sample the baked environment LUT.
vec3 SampleReflectionEnvironment(vec3 direction_world, float sky_light) {
    if (dot(direction_world, direction_world) < 1e-8) return vec3(0.0);
    return SkyLightFromLm(sky_light) * SampleSkyEnvironment(direction_world);
}

#endif // LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL
