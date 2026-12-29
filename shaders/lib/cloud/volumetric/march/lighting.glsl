#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/light/direct_irradiance.glsl"
#include "/lib/atmosphere/light/sky_light.glsl"
#include "/lib/atmosphere/optics/phase.glsl"
#include "/lib/cloud/volumetric/march/density.glsl"
#include "/lib/cloud/volumetric/march/geometry.glsl"

// Sun-to-antisolar handover window; the 1.4-2.7 km layer's own horizon dips 0.021-0.029,
// so the fade starts just past where the layer stops seeing the sun.
const float CLOUD_MOON_FADE_LOW = -0.07;
const float CLOUD_MOON_FADE_HIGH = -0.02;
// Holds the sun's color through the below-horizon band where the layer still catches it (fire clouds).
const float CLOUD_TWILIGHT_FADE_START = 0.03;
const float CLOUD_TWILIGHT_FADE_END = 0.08;
const float CLOUD_PHASE_KN_EPSILON = 7200.0;
const float CLOUD_PHASE_KN_NORMALIZATION = 113.761686;
const float CLOUD_PHASE_HG_MIDDLE_G = 0.835;
const vec3 CLOUD_PHASE_HG_WEIGHTS = vec3(0.595, 0.382, 0.023);
const float CLOUD_MS_ABSORPTION = 1.0 - CLOUD_MS_ALBEDO;
const float CLOUD_MS_DIFFUSE_ALBEDO = CLOUD_MS_ALBEDO / (1.0 + 2.95 * CLOUD_MS_ABSORPTION);
const float CLOUD_MS_DIFFUSE_WEIGHT = PHASE_ISOTROPIC * CLOUD_MS_DIFFUSE_ALBEDO * CLOUD_MS_DIFFUSE_ALBEDO;

float CloudMoonlightFactor(float sun_dir_y) {
    return 1.0 - smoothstep(CLOUD_MOON_FADE_LOW, CLOUD_MOON_FADE_HIGH, sun_dir_y);
}

// Sun while up, else its antipode: this pack's moon is the exact antipode of the sun.
vec3 CloudLightDirection(vec3 sun_dir, float moonlight_factor) {
    return moonlight_factor < 0.5 ? sun_dir : -sun_dir;
}

void CloudScatteringSetup(vec3 view_dir, vec3 light_dir, out vec3 phase_weight, out float diffuse_bias) {
    float cos_theta = clamp(dot(view_dir, light_dir), -1.0, 1.0);
    float phase_forward = PhaseHenyeyGreenstein(cos_theta, CLOUD_PHASE_FORWARD_G);
    float phase_middle = PhaseHenyeyGreenstein(cos_theta, CLOUD_PHASE_HG_MIDDLE_G);
    float phase_backward = PhaseHenyeyGreenstein(cos_theta, -CLOUD_PHASE_BACKWARD_G);
    float phase_hg = dot(CLOUD_PHASE_HG_WEIGHTS, vec3(phase_forward, phase_middle, phase_backward));
    float phase_kn = PhaseKleinNishina(cos_theta, CLOUD_PHASE_KN_EPSILON, CLOUD_PHASE_KN_NORMALIZATION);
    phase_weight.x = CLOUD_MS_ALBEDO * mix(phase_hg, phase_kn, CLOUD_PHASE_KN_WEIGHT);

    // Two deflections from the same HG lobe give g^2. Weights fit orders two and higher of the mixed phase.
    float narrow = PhaseHenyeyGreenstein(cos_theta, CLOUD_PHASE_FORWARD_G * CLOUD_PHASE_FORWARD_G);
    float broad = PhaseHenyeyGreenstein(cos_theta, CLOUD_PHASE_HG_MIDDLE_G * CLOUD_PHASE_HG_MIDDLE_G);
    const float albedo2 = CLOUD_MS_ALBEDO * CLOUD_MS_ALBEDO;
    const float strength = CLOUD_MS_FORWARD_STRENGTH * albedo2;
    phase_weight.y = strength * (0.286 * narrow + 0.549 * phase_middle + 0.051 * phase_backward);
    phase_weight.z = strength * albedo2 * CLOUD_MS_ALBEDO * 0.158 * broad;
    diffuse_bias = -0.11 + 0.4435 * light_dir.y + 0.693 / (9.0 - 8.0 * cos_theta)
        + cos_theta * (0.088 + 0.4025 * cos_theta + 0.3665 * light_dir.y);
}

float CloudDirectionalScattering(
        vec3 phase_weight,
        float diffuse_bias,
        float light_optical_depth,
        float local_extinction,
        float height_fraction,
        float column_optical_depth,
        float buildup) {
    // One exponential supplies the full, three-quarter and half optical depths.
    float quarter_transmittance = exp(-0.25 * light_optical_depth);
    float half_transmittance = quarter_transmittance * quarter_transmittance;
    float direct = phase_weight.x * half_transmittance * half_transmittance;
    float directional = light_optical_depth * half_transmittance
        * (phase_weight.y * quarter_transmittance + phase_weight.z * light_optical_depth);

    const float decay = 0.042 + 2.37 * CLOUD_MS_ABSORPTION;
    float column_gain = 1.0 + 0.73 * column_optical_depth / (1.0 + 0.159 * column_optical_depth);
    float diffuse = max(0.0, diffuse_bias + 1.034 * height_fraction) * column_gain;
    float multiple_scattering_source = CLOUD_MS_DIFFUSE_WEIGHT * diffuse / (1.0 + decay * light_optical_depth);
    float scattering_fraction = 1.0 - exp(-CLOUD_MS_FMS_SCALE_KM * local_extinction);
    float multiple_scattering_ratio = CLOUD_MS_ALBEDO * scattering_fraction;
    float fms_gain = 1.0 / (1.0 + column_optical_depth + light_optical_depth * 2.0)
        * (CLOUD_MS_ISOTROPIC * multiple_scattering_ratio) / (1.0 - multiple_scattering_ratio);
    const float edge_fill = 0.06;
    float diffuse_buildup = mix(edge_fill, 1.0 - edge_fill, buildup);
    multiple_scattering_source *= (2.0 - height_fraction) * diffuse_buildup + fms_gain * buildup;
    return direct + directional + multiple_scattering_source;
}

float CloudLightOpticalDepth(vec3 atmosphere_position, vec3 light_dir, float light_jitter) {
    float light_distance = min(CloudDistanceToShellExit(atmosphere_position, light_dir), CLOUD_LIGHT_MAX_DISTANCE_KM);
    float trace_distance = light_distance - CLOUD_LIGHT_START_OFFSET_KM;
    if (trace_distance <= 1.0e-5) return 0.0;

    float inverse_step_count = 1.0 / float(CLOUD_LIGHT_STEPS);
    // Split the trace evenly between linear and quadratic spacing. Jitter within
    // the middle half of each interval while integrating its full length.
    float linear_step = 0.5 * trace_distance * inverse_step_count;
    float quadratic_step = linear_step * inverse_step_count;
    float step_length = linear_step + quadratic_step;
    float interval_start = CLOUD_LIGHT_START_OFFSET_KM;
    float sample_fraction = 0.25 + 0.5 * light_jitter;
    float optical_depth = 0.0;
    for (int i = 0; i < CLOUD_LIGHT_STEPS; ++i) {
        float sample_distance = interval_start + sample_fraction * step_length;
        vec3 sample_position = atmosphere_position + light_dir * sample_distance;
        float sample_altitude_km = length(sample_position) - ATM_PLANET_R;
        float sample_height = CloudHeightFraction(sample_altitude_km);
#if defined(CLOUD_LIGHT_FINE_EROSION)
        float sample_column_optical_depth;
        float sample_density = CloudDensityFineErosion(
            sample_position.xz, sample_altitude_km, sample_height, sample_column_optical_depth);
#else
        float sample_density = CloudDensityMeanErosion(sample_position.xz, sample_height);
#endif // defined(CLOUD_LIGHT_FINE_EROSION)
        optical_depth += sample_density * step_length;
        interval_start += step_length;
        step_length += 2.0 * quadratic_step;
    }
    return optical_depth * CLOUD_ALPHA_EXTINCTION_SRGB_GRAY;
}

// Light and sky colors are scene AP1, sharing the sky LUT's Overworld white
// calibration; the compositor adds the background scaled by the signal's true
// transmittance. entry_position is the ray's first entry into the cloud layer:
// the base-altitude crossing below it, the top-altitude crossing above it, the
// camera position inside it.
vec3 RelightClouds(vec2 scattering, vec3 entry_position) {
    float entry_r = length(entry_position);
    float entry_r2 = entry_r * entry_r;
    float sun_mu = dot(entry_position, u_world_sun_dir) / entry_r;
    float moonlight_factor = CloudMoonlightFactor(u_world_sun_dir.y);
    float twilight_weight = 1.0 - smoothstep(CLOUD_TWILIGHT_FADE_START, CLOUD_TWILIGHT_FADE_END, -u_world_sun_dir.y);
    vec3 sun_color = vec3(0.0);
    vec3 moon_color = vec3(0.0);
    if (twilight_weight > 1.0 / 255.0) {
        sun_color = AtmosphereDirectIrradianceAt(entry_r, entry_r2, sun_mu, ATM_SOLAR) * twilight_weight;
    }
    if (moonlight_factor > 1.0 / 255.0) {
        moon_color = AtmosphereDirectIrradianceAt(entry_r, entry_r2, -sun_mu, ATM_MOON_IRR) * moonlight_factor;
    }
    // One traced direction, so the light color sums both illuminants.
    vec3 light_color = sun_color + moon_color;
    // The integrated sky weight already includes view absorption; only its incident color is evaluated here.
    vec3 ambient_sky_color = EvalSkyLightAverage() / PI;
    return scattering.x * light_color + ambient_sky_color * CLOUD_AMBIENT_STRENGTH * scattering.y;
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL
