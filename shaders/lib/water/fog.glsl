#ifndef LIB_WATER_FOG_GLSL
#define LIB_WATER_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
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
// 1 - exp(-4): probability of another collision within four mean free paths.
const float WATER_FOG_MS_NEIGHBORHOOD_SCATTER = 0.98168436;

// In-water sunlight path per metre of vertical drop (flat-surface air->water IOR 1.333 inlined).
float WaterLightPathPerMetre() {
#if defined(WORLD_END)
    float refract_sq = (1.0 / 1.333) * (1.0 / 1.333) * (1.0 - WorldLightDir().y * WorldLightDir().y);
    return inversesqrt(1.0 - refract_sq);
#else
    return u_water_light_path;
#endif // defined(WORLD_END)
}

// Lightmap depth proxy: 1 m at full sky access, growing to 15 m as sky light vanishes.
float WaterFogColumnDepthMetres(float skylight) {
    return max((1.0 - skylight) * 15.0, 1.0);
}

vec3 WaterFogMultipleScatterGain() {
    // Settings expose scattering and extinction independently; the local geometric series needs a bounded albedo.
    vec3 single_scatter_albedo = min(FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION, vec3(0.99));
    vec3 f_ms = single_scatter_albedo * WATER_FOG_MS_NEIGHBORHOOD_SCATTER;
    return f_ms / (1.0 - f_ms);
}

vec3 WaterFogDepthIntegral(vec3 depth_decay, float segment_length_m) {
    return (1.0 - exp(-depth_decay * segment_length_m)) / depth_decay;
}

// Reference-depth radiance for underwater reflection misses, where no fog segment is available.
vec3 FastWaterFogRadiance(vec3 light_color, vec3 ambient_color, float light_view_cosine, float skylight) {
    float depth_m = WaterFogColumnDepthMetres(skylight);
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 direct_gate = light_color * (skylight * skylight);
    vec3 sky_gate = ambient_color * skylight;
    vec3 direct_illumination = direct_gate * exp(-FAST_WATERFOG_EXTINCTION * (WaterLightPathPerMetre() * depth_m));
    vec3 sky_illumination = sky_gate * exp(-FAST_WATERFOG_EXTINCTION * depth_m);
    vec3 ms_gain = WaterFogMultipleScatterGain();
    vec3 illumination = direct_illumination * phase
        + sky_illumination * PHASE_ISOTROPIC
        + ms_gain * PHASE_ISOTROPIC * (direct_illumination + sky_illumination);
    return FAST_WATERFOG_SCATTERING / FAST_WATERFOG_EXTINCTION * illumination * u_water_wetness_gain;
}

// Integrates the depth-varying single and isotropic multiple scattering along one straight underwater view segment.
void FastWaterFogRender(
        inout vec3 color,
        float segment_length_m,
        float start_depth_m,
        float vertical_cos,
        float light_view_cosine,
        float skylight,
        vec3 light_color,
        vec3 ambient_color) {
    float length_m = max(segment_length_m, 0.0);
    float light_path = WaterLightPathPerMetre();
    vec3 sun_decay = FAST_WATERFOG_EXTINCTION * (1.0 - light_path * vertical_cos);
    vec3 sky_decay = FAST_WATERFOG_EXTINCTION * (1.0 - vertical_cos);
    vec3 sun_integral = exp(-FAST_WATERFOG_EXTINCTION * (light_path * start_depth_m))
        * WaterFogDepthIntegral(sun_decay, length_m);
    vec3 sky_integral = exp(-FAST_WATERFOG_EXTINCTION * start_depth_m)
        * WaterFogDepthIntegral(sky_decay, length_m);

    vec3 direct_gate = light_color * (skylight * skylight);
    vec3 sky_gate = ambient_color * skylight;
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 ms_gain = WaterFogMultipleScatterGain();
    vec3 illumination_integral = direct_gate * (phase * sun_integral)
        + sky_gate * (PHASE_ISOTROPIC * sky_integral)
        + ms_gain * PHASE_ISOTROPIC * (direct_gate * sun_integral + sky_gate * sky_integral);
    color = color * exp(-FAST_WATERFOG_EXTINCTION * length_m)
        + FAST_WATERFOG_SCATTERING * u_water_wetness_gain * illumination_integral;
}

// Caustics and fog use the same medium; the result is a scene Rec.2020 transmission vector.
vec3 WaterAbsorptionTransmittance(float dist) {
    return exp(-FAST_WATERFOG_EXTINCTION * dist);
}

#endif // LIB_WATER_FOG_GLSL
