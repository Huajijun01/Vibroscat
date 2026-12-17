#ifndef LIB_WATER_FOG_GLSL
#define LIB_WATER_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/atmosphere/optics/phase.glsl"


// Presets are local linear Rec.709 coefficients (1/m); Ocean anchors 555 nm to
// clear Great Barrier Reef reef/lagoon data, River is the river baseline, and
// Lake samples Lake Baikal deep-water absorption and scattering spectra.
#if WATER_FOG_PRESET == 0
const vec3 FAST_WATERFOG_SCATTERING = LINEAR_REC709_TO_REC2020 * vec3(0.048, 0.052, 0.059);
const vec3 FAST_WATERFOG_EXTINCTION = LINEAR_REC709_TO_REC2020 * vec3(0.372, 0.124, 0.096);
#elif WATER_FOG_PRESET == 1
const vec3 FAST_WATERFOG_SCATTERING = LINEAR_REC709_TO_REC2020 * vec3(0.112, 0.126, 0.144);
const vec3 FAST_WATERFOG_EXTINCTION = LINEAR_REC709_TO_REC2020 * vec3(0.624, 0.368, 0.432);
#elif WATER_FOG_PRESET == 2
const vec3 FAST_WATERFOG_SCATTERING = LINEAR_REC709_TO_REC2020 * vec3(0.017, 0.021, 0.025);
const vec3 FAST_WATERFOG_EXTINCTION = LINEAR_REC709_TO_REC2020 * vec3(0.314, 0.079, 0.073);
#else
const vec3 FAST_WATERFOG_SCATTERING = LINEAR_REC709_TO_REC2020
    * (vec3(WATER_FOG_SCATTERING_COLOR_R, WATER_FOG_SCATTERING_COLOR_G, WATER_FOG_SCATTERING_COLOR_B) * WATER_FOG_SCATTERING_BRIGHTNESS);
const vec3 FAST_WATERFOG_EXTINCTION = LINEAR_REC709_TO_REC2020
    * (vec3(WATER_FOG_EXTINCTION_COLOR_R, WATER_FOG_EXTINCTION_COLOR_G, WATER_FOG_EXTINCTION_COLOR_B) * WATER_FOG_EXTINCTION_BRIGHTNESS);
#endif // WATER_FOG_PRESET == 0
const vec3 FAST_WATERFOG_EXTINCTION_INVERSE = 1.0 / FAST_WATERFOG_EXTINCTION;
const vec3 FAST_WATERFOG_ALBEDO = FAST_WATERFOG_SCATTERING * FAST_WATERFOG_EXTINCTION_INVERSE;
const float WATER_FOG_LOG2E = 1.4426950408889634;
const vec3 FAST_WATERFOG_EXTINCTION_LOG2E = FAST_WATERFOG_EXTINCTION * WATER_FOG_LOG2E;
// f_ms survival fit to isotropic 1D transport; the effective-depth shape is a cubic approximation of its exact source-weighted mean.
const float WATER_FOG_MS_SURFACE_SURVIVAL = 0.39631;
const float WATER_FOG_MS_SATURATION_DEPTH_LOG2E = 1.42093 * WATER_FOG_LOG2E;
const float WATER_FOG_MS_SATURATION_DEPTH_LOG2E_INVERSE = 1.0 / WATER_FOG_MS_SATURATION_DEPTH_LOG2E;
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

// Lightmap depth proxy: 1 m at full sky access, growing to 15 m as sky light vanishes.
float WaterFogColumnDepthMetres(float skylight) {
    return max((1.0 - skylight) * 15.0, 1.0);
}

vec3 WaterFogMultipleScatterGain(vec3 effective_depth_log2e) {
    vec3 saturated_depth = min(effective_depth_log2e, vec3(WATER_FOG_MS_SATURATION_DEPTH_LOG2E));
    vec3 remaining = 1.0 - saturated_depth * WATER_FOG_MS_SATURATION_DEPTH_LOG2E_INVERSE;
    vec3 neighborhood_scatter = 1.0 - (1.0 - WATER_FOG_MS_SURFACE_SURVIVAL) * remaining * remaining;
    // Settings expose scattering and extinction independently; the local geometric series needs a bounded albedo.
    vec3 single_scatter_albedo = min(FAST_WATERFOG_ALBEDO, vec3(0.99));
    vec3 f_ms = single_scatter_albedo * neighborhood_scatter;
    return f_ms / (1.0 - f_ms);
}

// Reference-depth radiance for underwater reflection misses, where no fog segment is available.
vec3 FastWaterFogRadiance(vec3 light_color, vec3 ambient_color, float light_view_cosine, float skylight) {
    float depth_m = WaterFogColumnDepthMetres(skylight);
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 direct_gate = light_color * (skylight * skylight);
    vec3 sky_gate = ambient_color * skylight;
    vec3 depth_extinction = exp2(-FAST_WATERFOG_EXTINCTION_LOG2E * (WaterLightPathPerMetre() * depth_m));
    vec3 direct_term = direct_gate * depth_extinction;
    vec3 sky_term = sky_gate * depth_extinction;
    vec3 ms_gain = WaterFogMultipleScatterGain(FAST_WATERFOG_EXTINCTION_LOG2E * depth_m);
    vec3 direct_weight = vec3(phase) + ms_gain * PHASE_ISOTROPIC;
    vec3 sky_weight = (vec3(1.0) + ms_gain) * PHASE_ISOTROPIC;
    return FAST_WATERFOG_ALBEDO * (direct_term * direct_weight + sky_term * sky_weight) * u_water_wetness_gain;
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
    float sun_depth_factor = 1.0 - light_path * vertical_cos;
    float inv_sun_depth_factor = 1.0 / sun_depth_factor;
    vec3 start_extinction = FAST_WATERFOG_EXTINCTION_LOG2E * start_depth_m;
    vec3 length_extinction = FAST_WATERFOG_EXTINCTION_LOG2E * length_m;
    vec3 sun_segment_extinction = exp2(-length_extinction * sun_depth_factor);
    vec3 sun_integral = exp2(-start_extinction * light_path)
        * (1.0 - sun_segment_extinction) * FAST_WATERFOG_EXTINCTION_INVERSE * inv_sun_depth_factor;

    vec3 direct_gate = light_color * (skylight * skylight);
    vec3 sky_gate = ambient_color * skylight;
    float phase = PhaseCornetteShanks(light_view_cosine, FAST_WATERFOG_PHASE_G);
    vec3 depth_escape = 1.0 - sun_segment_extinction;
    vec3 source_weight_shape = depth_escape
        * (0.52203342 + depth_escape * (-0.04497149 + depth_escape * 0.43615975));
    vec3 effective_depth = start_extinction
        + (-vertical_cos) * (inv_sun_depth_factor * WATER_FOG_LOG2E) * source_weight_shape;
    vec3 ms_gain = WaterFogMultipleScatterGain(effective_depth);
    vec3 direct_weight = vec3(phase) + ms_gain * PHASE_ISOTROPIC;
    vec3 sky_weight = (vec3(1.0) + ms_gain) * PHASE_ISOTROPIC;
    vec3 illumination_integral = sun_integral * (direct_gate * direct_weight + sky_gate * sky_weight);
    color = color * exp2(-length_extinction)
        + FAST_WATERFOG_SCATTERING * u_water_wetness_gain * illumination_integral;
}

// Caustics and fog use the same medium; the result is a scene Rec.2020 transmission vector.
vec3 WaterAbsorptionTransmittance(float dist) {
    return exp(-FAST_WATERFOG_EXTINCTION * dist);
}

#endif // LIB_WATER_FOG_GLSL
