#ifndef LIB_WATER_FOG_GLSL
#define LIB_WATER_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/light_direction.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/atmosphere/optics/phase.glsl"


// Tuned lighting approximations, not measured optical properties.
// The player-authored coefficients are local linear Rec.709; the definition converts them to scene Rec.2020.
const vec3 FAST_WATERFOG_SCATTERING = LINEAR_REC709_TO_REC2020
    * (vec3(WATER_FOG_SCATTERING_COLOR_R, WATER_FOG_SCATTERING_COLOR_G, WATER_FOG_SCATTERING_COLOR_B) * WATER_FOG_SCATTERING_BRIGHTNESS);
const vec3 FAST_WATERFOG_EXTINCTION = LINEAR_REC709_TO_REC2020
    * (vec3(WATER_FOG_EXTINCTION_COLOR_R, WATER_FOG_EXTINCTION_COLOR_G, WATER_FOG_EXTINCTION_COLOR_B) * WATER_FOG_EXTINCTION_BRIGHTNESS);
// Tuned lighting approximations, not measured optical properties.
const float FAST_WATERFOG_PHASE_G = 0.15;

// In-water sunlight path per metre of vertical drop (flat-surface air->water IOR 1.333 inlined).
float WaterLightPathPerMetre() {
#if defined(WORLD_END)
    float refract_sq = (1.0 / 1.333) * (1.0 / 1.333) * (1.0 - WorldLightDir().y * WorldLightDir().y);
    return inversesqrt(1.0 - refract_sq);
#else
    return u_water_light_path;
#endif // defined(WORLD_END)
}

// Lightmap proxy matches caustics at ~1 m near-surface depth; shared with the
// underwater reflection fallback. skylight is the raw sky lightmap in 0..1
// driving both the brightness gates and the (1 - skylight) * 15 m column:
// the eye column underwater, the water surface lightmap above water.
vec3 FastWaterFogRadiance(vec3 light_color, vec3 ambient_color, float light_view_cosine, float skylight) {
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 water_tau = FAST_WATERFOG_EXTINCTION * max((1.0 - skylight) * 15.0, 1.0);
    vec3 illumination = ambient_color * exp(-water_tau) * (PHASE_ISOTROPIC * skylight)
        + light_color * exp(-water_tau * WaterLightPathPerMetre()) * (phase * skylight * skylight);
    return FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION * illumination * u_water_wetness_gain;
}

void FastWaterFogRender(inout vec3 color, float segment_length_m, vec3 fog_radiance) {
    vec3 transmittance = exp(-FAST_WATERFOG_EXTINCTION * max(segment_length_m, 0.0));
    color = color * transmittance + fog_radiance * (1.0 - transmittance);
}

// Caustics and fog use the same medium; the result is a scene Rec.2020 transmission vector.
vec3 WaterAbsorptionTransmittance(float dist) {
    return exp(-FAST_WATERFOG_EXTINCTION * dist);
}

#endif // LIB_WATER_FOG_GLSL
