#ifndef LIB_CLOUD_VOLUMETRIC_GLSL
#define LIB_CLOUD_VOLUMETRIC_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/medium.glsl"
#include "/lib/cloud/lighting.glsl"
#include "/lib/atmosphere/phase.glsl"

// Returns the unlit cloud signal: x = folded sun/moon weight, y = independently
// attenuated sky weight, z = true transmittance; RelightClouds applies the colors
// at the ray's first entry into the cloud layer.
vec3 MarchVolumetricClouds(vec3 camera_atmosphere_pos, vec3 view_dir, vec2 stbn_jitter,
    float march_start, float march_end, int step_count
) {
    float moonlight_factor = CloudMoonlightFactor(u_world_sun_dir.y);
    vec3 light_dir = CloudLightDirection(u_world_sun_dir, moonlight_factor);
    float light_cos_theta = clamp(dot(view_dir, light_dir), -1.0, 1.0);
    float light_phase_weight[CLOUD_MS_OCTAVES];
    CloudPhaseOctaves(light_cos_theta, light_phase_weight);
    float octave_attenuation[CLOUD_MS_OCTAVES];
    {
        float attenuation_factor = 1.0;
        for (int octave = 0; octave < CLOUD_MS_OCTAVES; ++octave) {
            octave_attenuation[octave] = attenuation_factor;
            attenuation_factor *= CLOUD_MS_ATTENUATION;
        }
    }

    // stbn_jitter is seeded by the pass main: screen pass (view texel, frameCounter), skybox (skybox
    // texel, frameCounter / 4). x = view march jitter, y = light march base; the stream offset decorrelates them.
    float interval_length = march_end - march_start;
    float light_scattering = 0.0;
    float sky_scattering = 0.0;
    float view_transmittance = 1.0;
    float inverse_step_count = 1.0 / float(step_count);
    float step_length = interval_length * inverse_step_count;
    float extinction_per_step = CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * step_length;

    // The sample density and its column optical depth are prefetched one step ahead;
    // the loop tail rotates the scalars, so that pairing must stay intact.
    float sample_distance = march_start + stbn_jitter.x * step_length;
    vec3 sample_position = camera_atmosphere_pos + view_dir * sample_distance;
    float sample_column_optical_depth;
    float sample_density = CloudViewDensityAt(sample_position.xz,
        length(sample_position) - ATM_PLANET_R, sample_column_optical_depth);
    for (int i = 0; i < max(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS); ++i) {
        if (i >= step_count) break;
        float next_distance = march_start + (float(i + 1) + stbn_jitter.x) * step_length;
        vec3 next_position = camera_atmosphere_pos + view_dir * next_distance;
        float next_column_optical_depth;
        float next_density = CloudViewDensityAt(next_position.xz,
            length(next_position) - ATM_PLANET_R, next_column_optical_depth);

        if (sample_density >= 1.0e-4) {
            float sample_r2 = dot(sample_position, sample_position);

            float reference_optical_depth = sample_density
                * (CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * CLOUD_EXTINCTION_PER_KM_TO_PER_M
                    * CLOUD_MS_REFERENCE_LENGTH_M);
            // Isotropized orders past the first: fms / (1 - fms); albedo < 1 bounds the series.
            float ms_unscattered = exp2(-max(reference_optical_depth, 0.0));
            float ms_fms = CLOUD_MS_SAT_ALBEDO * (1.0 - ms_unscattered);
            // (1 - a) + a * unscattered, not 1 - fms: subtracting rounded fms loses the high-tau term.
            float ms_remaining = (1.0 - CLOUD_MS_SAT_ALBEDO) + CLOUD_MS_SAT_ALBEDO * ms_unscattered;
            float isotropic_orders = CLOUD_MS_ISOTROPIC * PHASE_ISOTROPIC * (ms_fms / ms_remaining);

            float sample_light = 0.0;
            if (!PlanetHorizonOccluded(sample_position, sample_r2, light_dir, ATM_PLANET_R2)) {
                float light_jitter = fract(stbn_jitter.y + (float(i) + 0.5) * GOLDEN_RATIO_CONJUGATE);
                float light_optical_depth = CloudLightOpticalDepth(sample_position, light_dir,
                    light_jitter);
                sample_light = CloudDirectionalScattering(light_phase_weight,
                    octave_attenuation, light_optical_depth, isotropic_orders);
            }
            float optical_depth = sample_density * extinction_per_step;
            float segment_transmittance = exp(-optical_depth);
            float segment_absorption = 1.0 - segment_transmittance;
            float segment_weight = view_transmittance * segment_absorption;
            light_scattering += segment_weight * sample_light;
            float sky_access = 1.0 / (1.0 + sample_column_optical_depth);
            sky_scattering += segment_weight * sky_access;
            view_transmittance *= segment_transmittance;
            if (view_transmittance < 1.0e-4) break;
        }
        sample_position = next_position;
        sample_density = next_density;
        sample_column_optical_depth = next_column_optical_depth;
    }

    return vec3(light_scattering, sky_scattering, view_transmittance);
}

#endif // LIB_CLOUD_VOLUMETRIC_GLSL
