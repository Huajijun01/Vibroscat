#ifndef LIB_LIGHTING_LIGHTS_AMBIENT_LIGHT_GLSL
#define LIB_LIGHTING_LIGHTS_AMBIENT_LIGHT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/light/sky_light.glsl"
#include "/lib/lighting/lights/lightmap.glsl"

// ao = 1 where no screen-space AO exists (translucent).
vec3 SkyAmbientColor(vec3 normal_world, vec3 ao) {
    return mix(EvalSkyLightAverage() * 0.3, EvalSkyLight(normal_world), ao);
}

vec3 AmbientLightFloor() {
    return vec3(AMBIENT_FLOOR) + vec3(NIGHT_VISION_BRIGHTNESS) * nightVision;
}

vec3 WeightSkyAmbient(vec3 sky_irradiance, float lm_sky) {
#if defined(WORLD_NETHER)
    return sky_irradiance;
#else
    return sky_irradiance * SkyLightFromLm(lm_sky) * SKY_AMBIENT_STRENGTH;
#endif // defined(WORLD_NETHER)
}

vec3 AmbientLight(vec3 normal_world, vec3 ao, float lm_sky) {
    return WeightSkyAmbient(SkyAmbientColor(normal_world, ao), lm_sky) + AmbientLightFloor();
}

#if defined(RSM_DIRECTIONAL_SKY_ACTIVE)
// The directional integral already contains geometric sky occlusion, so raw
// AO attenuates only the ambient floor; GatherRSM must not reapply AO.
vec3 AmbientLightWithSkyVisibility(vec3 visible_sky, float raw_ao, float lm_sky) {
    return WeightSkyAmbient(visible_sky, lm_sky) + AmbientLightFloor() * raw_ao;
}
#endif // defined(RSM_DIRECTIONAL_SKY_ACTIVE)

#endif // LIB_LIGHTING_LIGHTS_AMBIENT_LIGHT_GLSL
