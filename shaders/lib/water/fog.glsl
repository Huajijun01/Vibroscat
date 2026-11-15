#ifndef LIB_WATER_FOG_GLSL
#define LIB_WATER_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/scattering/phase.glsl"


const vec3 FAST_WATERFOG_SCATTERING = vec3(0.2, 0.4, 0.4) * 0.04;
const vec3 FAST_WATERFOG_EXTINCTION = vec3(0.4, 0.19, 0.15) * 0.6;
// Tuned lighting approximations, not measured optical properties.
const float FAST_WATERFOG_PHASE_G = 0.15;

// In-water sunlight path per metre of vertical drop (flat-surface air->water IOR 1.333 inlined).
float WaterLightPathPerMetre() {
#if defined(WORLD_END)
    float refract_sq = (1.0 / 1.333) * (1.0 / 1.333)
        * (1.0 - u_world_light_dir.y * u_world_light_dir.y);
    return inversesqrt(1.0 - refract_sq);
#else
    return u_water_light_path;
#endif
}

// Lightmap proxy matches caustics at ~1 m near-surface depth; shared with the
// underwater reflection fallback.
vec3 FastWaterFogRadiance(vec3 light_color, vec3 ambient_color, float light_view_cosine) {
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
#if defined(WORLD_END)
    vec3 direct_transmittance = exp(-FAST_WATERFOG_EXTINCTION
        * (u_water_column_depth * WaterLightPathPerMetre()));
#else
    vec3 direct_transmittance = u_water_direct_transmittance;
#endif
    vec3 illumination = ambient_color * u_water_ambient_transmittance * (PHASE_ISOTROPIC * u_water_skylight)
        + light_color * direct_transmittance * (phase * u_water_skylight * u_water_skylight);
    return FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION
        * illumination * u_water_wetness_gain;
}

void FastWaterFogRender(inout vec3 color, float segment_length_m, vec3 fog_radiance) {
    vec3 transmittance = exp(-FAST_WATERFOG_EXTINCTION * max(segment_length_m, 0.0));
    color = color * transmittance + fog_radiance * (1.0 - transmittance);
}

// Caustics and fog use the same medium.
vec3 WaterAbsorptionTransmittance(float dist) {
    return exp(-FAST_WATERFOG_EXTINCTION * dist);
}

#endif // LIB_WATER_FOG_GLSL
