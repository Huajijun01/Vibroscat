#ifndef LIB_CLOUD_DENSITY_GLSL
#define LIB_CLOUD_DENSITY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

struct CloudDensityFrame {
    float coverage;
    float distribution_floor;
    float inv_coverage;
    vec2 camera_xz_km;
    vec2 distribution_uv_offset;
};

struct CloudHeightProfile {
    float height_fraction;
    float bottom_ramp;
    float fine_exposure;
};

// Mean of the baked R8 erosion volume, decoded to [0, 1].
const float CLOUD_VORONOISE_MEAN = 0.484805118;

float CloudRemapErosion(float density, float threshold) {
    threshold = saturate(threshold);
    return saturate((density - threshold) / max(1.0 - threshold, 1.0e-5));
}

// local_xz_km is camera-relative; the frame offset already carries camera XZ and wind advection.
vec2 CloudDistributionUV(vec2 local_xz_km, CloudDensityFrame frame) {
    return local_xz_km * (1.0 / CLOUD_DISTRIBUTION_SCALE_KM) + frame.distribution_uv_offset;
}

CloudDensityFrame CloudDensityFrameForRay() {
    CloudDensityFrame frame;
    frame.coverage = CLOUD_COVERAGE * (1.0 - rainStrength) + rainStrength;
    frame.distribution_floor = 1.0 - frame.coverage;
    frame.inv_coverage = 1.0 / max(frame.coverage, 1.0e-5);
    frame.camera_xz_km = u_cloud_absolute_km_offset;
    frame.distribution_uv_offset = frame.camera_xz_km * (1.0 / CLOUD_DISTRIBUTION_SCALE_KM)
        + vec2(frameTimeCounter * (CLOUD_WIND_SPEED / CLOUD_DISTRIBUTION_SCALE_KM), 0.0);
    return frame;
}

CloudHeightProfile CloudHeightProfileFor(float altitude_km) {
    CloudHeightProfile profile;
    profile.height_fraction = saturate((altitude_km - CLOUD_BASE_ALTITUDE)
        / max(CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE, 1.0e-5));
    profile.bottom_ramp = smoothstep(0.0, 0.2, profile.height_fraction);
    profile.fine_exposure = smoothstep(0.0, 0.5, profile.height_fraction) * 0.6 + 0.4;
    return profile;
}

float CloudBaseDensity(float distribution_density, CloudHeightProfile profile) {
    float top_fade = 1.0 - smoothstep(distribution_density * 0.4,
        distribution_density * 0.5 + 0.5, profile.height_fraction);
    return distribution_density * profile.bottom_ramp * top_fade;
}

// Caller owns the altitude-band test and the distribution fetch (the view march prefetches it one sample ahead).
float DecodeCloudDensity(vec3 atmosphere_position, CloudDensityFrame frame, CloudHeightProfile profile,
    float distribution_fetch
) {
    float result = 0.0;
    vec2 density_absolute_km = atmosphere_position.xz + frame.camera_xz_km;
    float distribution_density = saturate((distribution_fetch
        - frame.distribution_floor) * frame.inv_coverage);
    if (!(distribution_density < 0.001)) {
        float lq_density = CloudBaseDensity(distribution_density, profile);
        if (!(lq_density < 0.001)) {
            float detailed_noise = textureLod(utex_cloud_voronoise_tex,
                vec3(density_absolute_km, length(atmosphere_position) - ATM_PLANET_R) * CLOUD_FINE_EROSION_SCALE, 0.0).r;
            float hq_density = CloudRemapErosion(lq_density,
                detailed_noise * CLOUD_FINE_EROSION_STRENGTH * profile.fine_exposure);
            result = hq_density;
        }
    }
    return result;
}

float CloudDensityLowQuality(float distribution_density, CloudHeightProfile profile) {
    return CloudRemapErosion(CloudBaseDensity(distribution_density, profile),
        CLOUD_VORONOISE_MEAN * CLOUD_FINE_EROSION_STRENGTH * profile.fine_exposure);
}

// Fitted upward column integral of the mean-erosion field at erosion strength 0.7.
float CloudVerticalOpticalDepth(float distribution_density, float height_fraction) {
    float base_correction = max(0.3625 - height_fraction, 0.0);
    float column_root = max(0.0637 + 0.8728 * distribution_density
        - 1.19 * height_fraction
        - (1.19 / (2.0 * 0.3625)) * base_correction * base_correction, 0.0);
    return CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * CLOUD_THICKNESS_KM * column_root * column_root;
}

float SampleCloudDensityLowQuality(vec3 atmosphere_position, CloudDensityFrame frame, CloudHeightProfile profile
) {
    float result = 0.0;
    float distribution_density = saturate((
        textureLod(utex_cloud_distribution_tex,
            CloudDistributionUV(atmosphere_position.xz, frame), 0.0).r
        - frame.distribution_floor) * frame.inv_coverage);
    if (!(distribution_density < 0.001)) {
        result = CloudDensityLowQuality(distribution_density, profile);
    }
    return result;
}

#endif // LIB_CLOUD_DENSITY_GLSL
