#ifndef LIB_WATER_FOG_GLSL
#define LIB_WATER_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/color/spaces.glsl"
#include "/lib/atmosphere/phase.glsl"


// Tuned lighting approximations, not measured optical properties.
// The RGB pair is the local linear Rec.709 water medium.
const vec3 FAST_WATERFOG_SCATTERING = vec3(0.2, 0.4, 0.4) * 0.04;
const vec3 FAST_WATERFOG_EXTINCTION = vec3(0.4, 0.19, 0.15) * 0.6;
// Tuned lighting approximations, not measured optical properties.
const float FAST_WATERFOG_PHASE_G = 0.15;

// In-water sunlight path per metre of vertical drop (flat-surface air->water IOR 1.333 inlined).
float WaterLightPathPerMetre() {
#if defined(WORLD_END)
    float refract_sq = (1.0 / 1.333) * (1.0 / 1.333)
        * (1.0 - WorldLightDir().y * WorldLightDir().y);
    return inversesqrt(1.0 - refract_sq);
#else
    return u_water_light_path;
#endif
}

// Lightmap proxy matches caustics at ~1 m near-surface depth; shared with the
// underwater reflection fallback. skylight is the raw sky lightmap in 0..1
// driving both the brightness gates and the (1 - skylight) * 15 m column:
// the eye column underwater, the water surface lightmap above water.
vec3 FastWaterFogRadiance(vec3 light_color, vec3 ambient_color, float light_view_cosine, float skylight) {
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 water_tau = FAST_WATERFOG_EXTINCTION * max((1.0 - skylight) * 15.0, 1.0);
    vec3 illumination = (LINEAR_REC2020_TO_REC709 * ambient_color) * exp(-water_tau) * (PHASE_ISOTROPIC * skylight)
        + (LINEAR_REC2020_TO_REC709 * light_color) * exp(-water_tau * WaterLightPathPerMetre()) * (phase * skylight * skylight);
    return LINEAR_REC709_TO_REC2020 * (FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION
        * illumination * u_water_wetness_gain);
}

void FastWaterFogRender(inout vec3 color, float segment_length_m, vec3 fog_radiance) {
    vec3 transmittance = exp(-FAST_WATERFOG_EXTINCTION * max(segment_length_m, 0.0));
    color = LINEAR_REC709_TO_REC2020 * ((LINEAR_REC2020_TO_REC709 * color) * transmittance
        + (LINEAR_REC2020_TO_REC709 * fog_radiance) * (1.0 - transmittance));
}

// Caustics and fog use the same medium; the result is a local linear Rec.709 transmission vector.
vec3 WaterAbsorptionTransmittance(float dist) {
    return exp(-FAST_WATERFOG_EXTINCTION * dist);
}

#endif // LIB_WATER_FOG_GLSL
