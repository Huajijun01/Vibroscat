#ifndef LIB_LIGHTING_LIGHTS_SUNLIGHT_GLSL
#define LIB_LIGHTING_LIGHTS_SUNLIGHT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/cloud/volumetric/shadow.glsl"
#include "/lib/lighting/lights/lightmap.glsl"

#if defined(DIM_OVERWORLD_OR_END)
float SurfaceSunlightTransmittance(vec3 world_pos, float lm_sky) {
    float transmission = SunlightLeakGate(lm_sky);
#if defined(CLOUD_SHADOW_ACTIVE)
    if (transmission > 0.0) transmission *= CloudShadowTransmittance(world_pos);
#endif // defined(CLOUD_SHADOW_ACTIVE)
    return transmission;
}

float ForwardSunlightVisibility(vec3 world_pos, float lm_sky, vec3 shadow_proj, bool sample_shadow_map) {
    float visibility = SurfaceSunlightTransmittance(world_pos, lm_sky);
    if (sample_shadow_map && visibility > 0.0) {
        visibility *= textureLod(shadowtex1, shadow_proj, 0.0);
    }
    return visibility;
}
#endif // defined(DIM_OVERWORLD_OR_END)

#endif // LIB_LIGHTING_LIGHTS_SUNLIGHT_GLSL
