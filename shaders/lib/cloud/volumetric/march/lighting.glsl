#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/light/illumination.glsl"
#include "/lib/atmosphere/light/sky_light.glsl"
#include "/lib/cloud/volumetric/march/medium.glsl"
#include "/lib/cloud/volumetric/march/geometry.glsl"
#include "/lib/atmosphere/optics/phase.glsl"

// Extinction (km^-1) times this length (m) gives the dimensionless reference optical depth.
const float CLOUD_MS_REFERENCE_LENGTH_M = 700.0;
const int CLOUD_MS_OCTAVES = 6;
// Sun-to-antisolar handover window; the 1.4-2.7 km layer's own horizon dips 0.021-0.029,
// so the fade starts just past where the layer stops seeing the sun.
const float CLOUD_MOON_FADE_LOW = -0.07;
const float CLOUD_MOON_FADE_HIGH = -0.02;
// Holds the sun's color through the below-horizon band where the layer still catches it (fire clouds).
const float CLOUD_TWILIGHT_FADE_START = 0.03;
const float CLOUD_TWILIGHT_FADE_END = 0.08;
const float CLOUD_EXTINCTION_PER_KM_TO_PER_M = 0.001;

// Isotropized orders past the first: fms / (1 - fms); albedo < 1 bounds the series.
float IsotropizedMultipleScatterOrders(float reference_optical_depth,
        float saturation_albedo, float isotropic_strength) {
    float ms_unscattered = exp2(-reference_optical_depth);
    float ms_fms = saturation_albedo * (1.0 - ms_unscattered);
    // (1 - a) + a * unscattered, not 1 - fms: subtracting rounded fms loses the high-tau term.
    float ms_remaining = (1.0 - saturation_albedo) + saturation_albedo * ms_unscattered;
    return isotropic_strength * PHASE_ISOTROPIC * (ms_fms / ms_remaining);
}

float CloudMoonlightFactor(float sun_dir_y) {
    return 1.0 - smoothstep(CLOUD_MOON_FADE_LOW, CLOUD_MOON_FADE_HIGH, sun_dir_y);
}

// Sun while up, else its antipode: this pack's moon is the exact antipode of the sun.
vec3 CloudLightDirection(vec3 sun_dir, float moonlight_factor) {
    return moonlight_factor < 0.5 ? sun_dir : -sun_dir;
}

void CloudScatteringSetup(vec3 view_dir, vec3 light_dir,
    out float phase_weight[CLOUD_MS_OCTAVES],
    out float octave_attenuation[CLOUD_MS_OCTAVES]
) {
    float cos_theta = clamp(dot(view_dir, light_dir), -1.0, 1.0);
    float contribution_factor = 1.0;
    float eccentricity_factor = 1.0;
    float attenuation_factor = 1.0;
    for (int octave = 0; octave < CLOUD_MS_OCTAVES; ++octave) {
        float forward_g = CLOUD_PHASE_FORWARD_G * eccentricity_factor;
        float backward_g = CLOUD_PHASE_BACKWARD_G * eccentricity_factor;
        phase_weight[octave] = PhaseHenyeyGreensteinDualLobe(
            cos_theta, forward_g, backward_g) * contribution_factor;
        octave_attenuation[octave] = attenuation_factor;
        contribution_factor *= CLOUD_MS_CONTRIBUTION;
        eccentricity_factor *= CLOUD_MS_ECCENTRICITY;
        attenuation_factor *= CLOUD_MS_ATTENUATION;
    }
}

// 1 / (1 + optical depth) approximates the per-octave falloff of the higher scattering orders.
float CloudDirectionalScattering(float phase_weight[CLOUD_MS_OCTAVES],
    float octave_attenuation[CLOUD_MS_OCTAVES], float light_optical_depth,
    float isotropic_orders
) {
    float scattering = 0.0;
    for (int octave = 0; octave < CLOUD_MS_OCTAVES; ++octave) {
        scattering += phase_weight[octave]
            / (light_optical_depth * octave_attenuation[octave] + 1.0);
    }
    return scattering + isotropic_orders / (1.0 + light_optical_depth);
}

float CloudLightOpticalDepth(vec3 atmosphere_position, vec3 light_dir, float light_jitter) {
    float light_distance = min(
        CloudDistanceToShellExit(atmosphere_position, light_dir),
        CLOUD_LIGHT_MAX_DISTANCE_KM
    );
    float trace_distance = light_distance - CLOUD_LIGHT_START_OFFSET_KM;
    if (trace_distance <= 1.0e-5) return 0.0;

    float inverse_step_count = 1.0 / float(CLOUD_LIGHT_STEPS);
    float base_step_length = trace_distance * inverse_step_count * inverse_step_count;
    float step_length = base_step_length * (1.0 + 2.0 * light_jitter);
    float sample_distance = CLOUD_LIGHT_START_OFFSET_KM
        + light_jitter * light_jitter * base_step_length;
    float optical_depth = 0.0;
    for (int i = 0; i < CLOUD_LIGHT_STEPS; ++i) {
        // Quadratic positions (i + jitter)^2 * base make the segment lengths an arithmetic
        // sequence with common difference 2 * base; the min pins the last segment at
        // light_distance, and the weights cover the trace except its leading jitter^2 * base sliver.
        vec3 sample_position = atmosphere_position + light_dir * sample_distance;
        float sample_altitude_km = length(sample_position) - ATM_PLANET_R;
        float sample_density = CloudDensityMeanErosion(sample_position.xz,
            CloudHeightFraction(sample_altitude_km));
        optical_depth += sample_density
            * CLOUD_ALPHA_EXTINCTION_SRGB_GRAY
            * min(step_length, light_distance - sample_distance);
        sample_distance += step_length;
        step_length += 2.0 * base_step_length;
    }
    return optical_depth;
}

// Light and sky colors are scene Rec.2020, sharing the sky LUT's Overworld white
// calibration; the compositor adds the background scaled by the signal's true
// transmittance. entry_position is the ray's first entry into the cloud layer:
// the base-altitude crossing below it, the top-altitude crossing above it, the
// camera position inside it.
vec3 RelightClouds(vec2 scattering, vec3 entry_position) {
    float entry_r = length(entry_position);
    float entry_r2 = entry_r * entry_r;
    float sun_mu = dot(entry_position, u_world_sun_dir) / entry_r;
    float moonlight_factor = CloudMoonlightFactor(u_world_sun_dir.y);
    float twilight_weight = 1.0 - smoothstep(CLOUD_TWILIGHT_FADE_START,
        CLOUD_TWILIGHT_FADE_END, -u_world_sun_dir.y);
    vec3 sun_color = vec3(0.0);
    vec3 moon_color = vec3(0.0);
    if (twilight_weight > 1.0 / 255.0) {
        sun_color = AtmosphereDirectIrradianceAt(entry_r, entry_r2, sun_mu,
            ATM_SOLAR) * twilight_weight;
    }
    if (moonlight_factor > 1.0 / 255.0) {
        moon_color = AtmosphereDirectIrradianceAt(entry_r, entry_r2, -sun_mu,
            ATM_MOON_IRR) * moonlight_factor;
    }
    // One traced direction, so the light color sums both illuminants.
    vec3 light_color = sun_color + moon_color;
    // The integrated sky weight already includes view absorption; only its incident color is evaluated here.
    vec3 ambient_sky_color = EvalSkyLightAverage() / PI;
    return scattering.x * light_color
        + ambient_sky_color * CLOUD_AMBIENT_STRENGTH * scattering.y;
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_LIGHTING_GLSL
