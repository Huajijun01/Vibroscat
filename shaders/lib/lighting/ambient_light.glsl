#ifndef LIB_LIGHTING_AMBIENT_LIGHT_GLSL
#define LIB_LIGHTING_AMBIENT_LIGHT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/sky_light.glsl"
#include "/lib/lighting/lightmap.glsl"

// ao = 1 where no screen-space AO exists (translucent).
vec3 SkyAmbientColor(vec3 normal_world, vec3 ao) {
    return mix(EvalSkyLightAverage() * 0.3, EvalSkyLight(normal_world), ao);
}

vec3 AmbientLightFloor() {
    return vec3(AMBIENT_FLOOR) + vec3(NIGHT_VISION_BRIGHTNESS) * nightVision;
}

vec3 AmbientLight(vec3 normal_world, vec3 ao, float lm_sky) {
#if defined(WORLD_NETHER)
    return SkyAmbientColor(normal_world, ao) + AmbientLightFloor();
#else
    return SkyAmbientColor(normal_world, ao) * SkyLightFromLm(lm_sky)
        * SKY_AMBIENT_STRENGTH + AmbientLightFloor();
#endif
}

#if defined(RSM_DIRECTIONAL_SKY_ACTIVE)
// The directional integral already contains geometric sky occlusion, so raw
// AO attenuates only the ambient floor; GatherRSM must not reapply AO.
vec3 AmbientLightWithSkyVisibility(vec3 visible_sky, float raw_ao, float lm_sky) {
    return visible_sky * SkyLightFromLm(lm_sky) * SKY_AMBIENT_STRENGTH
        + AmbientLightFloor() * raw_ao;
}
#endif

#endif // LIB_LIGHTING_AMBIENT_LIGHT_GLSL
