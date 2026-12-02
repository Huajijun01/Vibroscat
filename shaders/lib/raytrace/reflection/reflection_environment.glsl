#ifndef LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL
#define LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/lut/skybox_uv.glsl"
#if defined(WORLD_NETHER)
#include "/lib/atmosphere/sky/nether_medium.glsl"
#endif
#include "/lib/atmosphere/light/sky_light.glsl"
#include "/lib/lighting/lights/lightmap.glsl"

vec3 SampleSkyEnvironment(vec3 direction_world) {
#if defined(WORLD_NETHER)
    return NetherEnvironmentBaseRadiance();
#else
    return textureLod(usam_sky_radiance, SkyRadianceUV(direction_world), 0.0).rgb;
#endif
}

// direction_world is a unit world-space vector. Returns scene Rec.2020 radiance
// attenuated by the sky lightmap. The Nether uses its lava environment SH; other
// dimensions sample the baked environment LUT.
vec3 SampleReflectionEnvironment(vec3 direction_world,
        float perceptual_roughness, float sky_light) {
    if (dot(direction_world, direction_world) < 1e-8) return vec3(0.0);
#if defined(WORLD_NETHER)
    return SkyLightFromLm(sky_light)
        * EvalSkyRadiance(direction_world, perceptual_roughness);
#else
    return SkyLightFromLm(sky_light) * SampleSkyEnvironment(direction_world);
#endif
}

#endif // LIB_RAYTRACE_REFLECTION_REFLECTION_ENVIRONMENT_GLSL
