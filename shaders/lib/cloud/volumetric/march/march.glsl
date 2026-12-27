#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/noise.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/volumetric/march/density.glsl"
#include "/lib/cloud/volumetric/march/geometry.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"

// Seeded by the pass main: screen pass (view texel, frameCounter), skybox (skybox
// texel, frameCounter / 4). The stream offset decorrelates the two marches.
void CloudJitterFromSTBN(ivec2 texel, int noise_frame, out float view_jitter, out float light_jitter) {
    view_jitter = SampleSTBN(texel, noise_frame);
    light_jitter = SampleSTBN(texel, noise_frame + STBN_STREAM_3);
}

// Returns the unlit cloud signal: x = folded sun/moon weight, y = independently
// attenuated sky weight, z = true transmittance; RelightClouds applies the colors
// at the ray's first entry into the cloud layer.
vec3 MarchVolumetricClouds(
        vec3 camera_atmosphere_pos,
        vec3 view_dir,
        float view_jitter,
        float light_jitter,
        float march_start,
        float march_end) {
    float moonlight_factor = CloudMoonlightFactor(u_world_sun_dir.y);
    vec3 light_dir = CloudLightDirection(u_world_sun_dir, moonlight_factor);
    vec3 phase_weight;
    float diffuse_bias;
    CloudScatteringSetup(view_dir, light_dir, phase_weight, diffuse_bias);
    float sky_bias = 0.34 + 0.45 * view_dir.y;

    float interval_length = march_end - march_start;
    int step_count = CloudStepCountForChord(interval_length);
    float light_scattering = 0.0;
    float sky_scattering = 0.0;
    float view_transmittance = 1.0;
    float inverse_step_count = 1.0 / float(step_count);
    float step_length = interval_length * inverse_step_count;

    // Keep height and column optical depth paired with the prefetched density.
    float sample_distance = march_start + view_jitter * step_length;
    vec3 sample_position = camera_atmosphere_pos + view_dir * sample_distance;
    float sample_altitude_km = length(sample_position) - ATM_PLANET_R;
    float sample_height = CloudHeightFraction(sample_altitude_km);
    float sample_column_optical_depth;
    float sample_density = CloudDensityFineErosion(sample_position.xz, sample_altitude_km, sample_height, sample_column_optical_depth);
    for (int i = 0; i < max(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS); ++i) {
        if (i >= step_count) break;
        float next_distance = march_start + (float(i + 1) + view_jitter) * step_length;
        vec3 next_position = camera_atmosphere_pos + view_dir * next_distance;
        float next_altitude_km = length(next_position) - ATM_PLANET_R;
        float next_height = CloudHeightFraction(next_altitude_km);
        float next_column_optical_depth;
        float next_density = CloudDensityFineErosion(next_position.xz, next_altitude_km, next_height, next_column_optical_depth);

        if (sample_density >= 1.0e-4) {
            float extinction = sample_density * CLOUD_ALPHA_EXTINCTION_SRGB_GRAY;
            float segment_transmittance = exp(-extinction * step_length);
            float segment_weight = view_transmittance * (1.0 - segment_transmittance);

            float sample_r2 = dot(sample_position, sample_position);
            if (!PlanetHorizonOccluded(sample_position, sample_r2, light_dir, ATM_PLANET_R2)) {
                float sample_light_jitter = fract(light_jitter + (float(i) + 0.5) * GOLDEN_RATIO_CONJUGATE);
                float light_optical_depth = CloudLightOpticalDepth(sample_position, light_dir, sample_light_jitter);
                // Average the accumulated opacity at the two ends of the segment.
                float buildup = 1.0 - 0.5 * view_transmittance * (1.0 + segment_transmittance);
                light_scattering += segment_weight * CloudDirectionalScattering(
                    phase_weight, diffuse_bias, light_optical_depth, extinction,
                    sample_height, sample_column_optical_depth, buildup);
            }
            float sky_access = saturate((sky_bias + 1.48 * sample_height)
                / (1.0 + 0.176 * sample_column_optical_depth + 0.093 * extinction));
            sky_scattering += segment_weight * sky_access;
            view_transmittance *= segment_transmittance;
            if (view_transmittance < 1.0e-4) break;
        }
        sample_position = next_position;
        sample_height = next_height;
        sample_density = next_density;
        sample_column_optical_depth = next_column_optical_depth;
    }

    return vec3(light_scattering, sky_scattering, view_transmittance);
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_MARCH_GLSL
