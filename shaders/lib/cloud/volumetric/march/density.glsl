#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_DENSITY_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_DENSITY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"

// The profile stores the weather threshold above this floor, before fine erosion.
const float CLOUD_PROFILE_FLOOR = 0.17;
const float CLOUD_PROFILE_PERIOD_KM = 4.8;
const float CLOUD_EROSION_DEPTH = 0.22 * CLOUD_FINE_EROSION_STRENGTH;
const float CLOUD_EROSION_MEAN = 0.4951232;

vec2 CloudAdvectedXZKm(vec2 local_xz_km) {
    return local_xz_km + u_cloud_absolute_km_offset + vec2(frameTimeCounter * CLOUD_WIND_SPEED, 0.0);
}

float CloudDistributionDensity(vec2 advected_xz_km) {
    float inv_coverage = mix(1.0 / CLOUD_COVERAGE, 1.0 / 1.2, u_rain_strength);
    float distribution_fetch = textureLod(utex_cloud_distribution_tex, advected_xz_km / CLOUD_DISTRIBUTION_SCALE_KM, 0.0).r;
    return smoothstep(0.0, 1.0, 1.0 - (1.0 - distribution_fetch) * inv_coverage);
}

// Square-root fit to the upward mean-erosion column averaged over the profile tile at unit erosion strength.
float CloudColumnOpticalDepthCore(float distribution_density, float height_fraction) {
    float column_root = max(0.37094 * distribution_density - 0.06195 - 0.36868 * height_fraction * height_fraction, 0.0);
    return CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * CLOUD_THICKNESS_KM * column_root * column_root;
}

float CloudBillowProfile(vec2 advected_xz_km, float height_fraction) {
    // Only XZ tiles. The first and last slice centers coincide with the shell boundaries.
    float slice_uv = (height_fraction * 31.0 + 0.5) / 32.0;
    return textureLod(utex_cloud_billows, vec3(advected_xz_km / CLOUD_PROFILE_PERIOD_KM, slice_uv), 0.0).r;
}

float CloudProfileDensity(float profile, float height_fraction) {
    float density_scale = smoothstep(0.0, 0.21, height_fraction) * (0.045 + 0.198 * height_fraction);
    return saturate(profile * 12.0) * density_scale;
}

float CloudDensityFineErosion(vec2 local_xz_km, float altitude_km, float height_fraction, out float column_optical_depth) {
    vec2 advected_xz_km = CloudAdvectedXZKm(local_xz_km);
    float distribution_density = CloudDistributionDensity(advected_xz_km);
    column_optical_depth = CloudColumnOpticalDepthCore(distribution_density, height_fraction);
    float profile = distribution_density - CLOUD_PROFILE_FLOOR;
    if (profile <= 0.0) return 0.0;

    profile -= CloudBillowProfile(advected_xz_km, height_fraction);
    if (profile <= 0.0) return 0.0;

    // The bank and billows move together through stationary fine detail.
    vec3 absolute_km = vec3(local_xz_km + u_cloud_absolute_km_offset, altitude_km);
    float erosion = textureLod(utex_cloud_erosion, absolute_km * CLOUD_FINE_EROSION_SCALE, 0.0).r;
    float height_exposure = smoothstep(0.0, 0.4, height_fraction);
    float contrast = 1.0 + (CLOUD_EROSION_MEAN - erosion) * (CLOUD_FINE_EROSION_STRENGTH) * height_exposure;
    return CloudProfileDensity(profile - erosion * CLOUD_EROSION_DEPTH, height_fraction) * contrast;
}

float CloudDensityMeanErosion(vec2 local_xz_km, float height_fraction) {
    vec2 advected_xz_km = CloudAdvectedXZKm(local_xz_km);
    float profile = CloudDistributionDensity(advected_xz_km) - (CLOUD_PROFILE_FLOOR + CLOUD_EROSION_MEAN * CLOUD_EROSION_DEPTH);
    if (profile <= 0.0) return 0.0;

    return CloudProfileDensity(profile - CloudBillowProfile(advected_xz_km, height_fraction), height_fraction);
}

float CloudShadowColumnOpticalDepth(vec2 distribution_xz_km, float height_fraction) {
    float distribution_density = CloudDistributionDensity(CloudAdvectedXZKm(distribution_xz_km));
    return CloudColumnOpticalDepthCore(distribution_density, height_fraction);
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_DENSITY_GLSL
