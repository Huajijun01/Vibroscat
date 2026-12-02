#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/optics/phase.glsl"
#include "/lib/cloud/volumetric/march/medium.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"
#include "/lib/cloud/volumetric/march/geometry.glsl"

// Seeded by the pass main: screen pass (view texel, frameCounter), skybox (skybox
// texel, frameCounter / 4). The stream offset decorrelates the two marches.
void CloudJitterFromSTBN(ivec2 texel, int noise_frame,
    out float view_jitter, out float light_jitter
) {
    view_jitter = SampleSTBN(texel, noise_frame);
    light_jitter = SampleSTBN(texel, noise_frame + STBN_STREAM_3);
}

// Returns the unlit cloud signal: x = folded sun/moon weight, y = independently
// attenuated sky weight, z = true transmittance; RelightClouds applies the colors
// at the ray's first entry into the cloud layer.
vec3 MarchVolumetricClouds(vec3 camera_atmosphere_pos, vec3 view_dir,
    float view_jitter, float light_jitter, float march_start, float march_end
) {
    float moonlight_factor = CloudMoonlightFactor(u_world_sun_dir.y);
    vec3 light_dir = CloudLightDirection(u_world_sun_dir, moonlight_factor);
    float light_phase_weight[CLOUD_MS_OCTAVES];
    float octave_attenuation[CLOUD_MS_OCTAVES];
    CloudScatteringSetup(view_dir, light_dir, light_phase_weight, octave_attenuation);

    float interval_length = march_end - march_start;
    int step_count = CloudStepCountForChord(interval_length);
    float light_scattering = 0.0;
    float sky_scattering = 0.0;
    float view_transmittance = 1.0;
    float inverse_step_count = 1.0 / float(step_count);
    float step_length = interval_length * inverse_step_count;
    float extinction_per_step = CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * step_length;

    // The sample density and its column optical depth are prefetched one step ahead;
    // the loop tail rotates the scalars, so that pairing must stay intact.
    float sample_distance = march_start + view_jitter * step_length;
    vec3 sample_position = camera_atmosphere_pos + view_dir * sample_distance;
    float sample_altitude_km = length(sample_position) - ATM_PLANET_R;
    float sample_column_optical_depth;
    float sample_density = CloudDensityFineErosion(sample_position.xz, sample_altitude_km,
        CloudHeightFraction(sample_altitude_km), sample_column_optical_depth);
    for (int i = 0; i < max(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS); ++i) {
        if (i >= step_count) break;
        float next_distance = march_start + (float(i + 1) + view_jitter) * step_length;
        vec3 next_position = camera_atmosphere_pos + view_dir * next_distance;
        float next_altitude_km = length(next_position) - ATM_PLANET_R;
        float next_column_optical_depth;
        float next_density = CloudDensityFineErosion(next_position.xz, next_altitude_km,
            CloudHeightFraction(next_altitude_km), next_column_optical_depth);

        if (sample_density >= 1.0e-4) {
            float sample_r2 = dot(sample_position, sample_position);

            float reference_optical_depth = sample_density
                * (CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * CLOUD_EXTINCTION_PER_KM_TO_PER_M
                    * CLOUD_MS_REFERENCE_LENGTH_M);
            // Isotropized orders past the first: fms / (1 - fms); albedo < 1 bounds the series.
            float ms_unscattered = exp2(-reference_optical_depth);
            float ms_fms = CLOUD_MS_SAT_ALBEDO * (1.0 - ms_unscattered);
            // (1 - a) + a * unscattered, not 1 - fms: subtracting rounded fms loses the high-tau term.
            float ms_remaining = (1.0 - CLOUD_MS_SAT_ALBEDO)
                + CLOUD_MS_SAT_ALBEDO * ms_unscattered;
            float isotropic_orders = CLOUD_MS_ISOTROPIC * PHASE_ISOTROPIC
                * (ms_fms / ms_remaining);

            float sample_light = 0.0;
            if (!PlanetHorizonOccluded(sample_position, sample_r2, light_dir, ATM_PLANET_R2)) {
                float sample_light_jitter = fract(light_jitter
                    + (float(i) + 0.5) * GOLDEN_RATIO_CONJUGATE);
                float light_optical_depth = CloudLightOpticalDepth(sample_position, light_dir,
                    sample_light_jitter);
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

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL
