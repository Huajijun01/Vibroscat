#ifndef LIB_CLOUD_MEDIUM_GLSL
#define LIB_CLOUD_MEDIUM_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// Mean of the baked R8 erosion volume, decoded to [0, 1].
const float CLOUD_VORONOISE_MEAN = 0.484805118;

// local_xz_km is camera-relative; the offset already carries camera XZ and wind advection.
vec2 CloudDistributionUV(vec2 local_xz_km, vec2 distribution_uv_offset) {
    return local_xz_km * (1.0 / CLOUD_DISTRIBUTION_SCALE_KM) + distribution_uv_offset;
}

vec2 CloudDistributionUvOffset() {
    vec2 camera_xz_km = u_cloud_absolute_km_offset;
    return camera_xz_km * (1.0 / CLOUD_DISTRIBUTION_SCALE_KM)
        + vec2(frameTimeCounter * (CLOUD_WIND_SPEED / CLOUD_DISTRIBUTION_SCALE_KM), 0.0);
}

float CloudHeightFraction(float altitude_km) {
    return saturate((altitude_km - CLOUD_BASE_ALTITUDE)
        / max(CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE, 1.0e-5));
}

float CloudRemapErosion(float density, float threshold) {
    threshold = saturate(threshold);
    return saturate((density - threshold) / max(1.0 - threshold, 1.0e-5));
}

float CloudBaseDensity(float distribution_density, float height_fraction) {
    float bottom_ramp = smoothstep(0.0, 0.2, height_fraction);
    float top_fade = 1.0 - smoothstep(distribution_density * 0.4,
        distribution_density * 0.5 + 0.5, height_fraction);
    return distribution_density * bottom_ramp * top_fade;
}

bool CloudInLayer(float altitude_km) {
    return altitude_km > CLOUD_BASE_ALTITUDE && altitude_km < CLOUD_TOP_ALTITUDE;
}

// Fitted upward column integral of the mean-erosion field at erosion strength 0.7.
float CloudColumnOpticalDepthCore(float distribution_density, float height_fraction) {
    float base_correction = max(0.3625 - height_fraction, 0.0);
    float column_root = max(0.0637 + 0.8728 * distribution_density
        - 1.19 * height_fraction
        - (1.19 / (2.0 * 0.3625)) * base_correction * base_correction, 0.0);
    return CLOUD_ALPHA_EXTINCTION_SRGB_GRAY * CLOUD_THICKNESS_KM * column_root * column_root;
}

float CloudViewDensityAt(vec2 local_xz_km, float altitude_km, out float column_optical_depth) {
    column_optical_depth = 0.0;
    if (!CloudInLayer(altitude_km)) return 0.0;

    float coverage = CLOUD_COVERAGE * (1.0 - rainStrength) + rainStrength;
    float distribution_floor = 1.0 - coverage;
    float inv_coverage = 1.0 / max(coverage, 1.0e-5);
    float height_fraction = CloudHeightFraction(altitude_km);
    float distribution_fetch = textureLod(utex_cloud_distribution_tex,
        CloudDistributionUV(local_xz_km, CloudDistributionUvOffset()), 0.0).r;
    float distribution_density = saturate((distribution_fetch - distribution_floor) * inv_coverage);
    if (!(distribution_density < 0.001)) {
        float lq_density = CloudBaseDensity(distribution_density, height_fraction);
        if (!(lq_density < 0.001)) {
            float fine_exposure = smoothstep(0.0, 0.5, height_fraction) * 0.6 + 0.4;
            vec2 density_absolute_km = local_xz_km + u_cloud_absolute_km_offset;
            float detailed_noise = textureLod(utex_cloud_voronoise_tex,
                vec3(density_absolute_km, altitude_km) * CLOUD_FINE_EROSION_SCALE, 0.0).r;
            column_optical_depth = CloudColumnOpticalDepthCore(distribution_density, height_fraction);
            return CloudRemapErosion(lq_density,
                detailed_noise * CLOUD_FINE_EROSION_STRENGTH * fine_exposure);
        }
    }
    return 0.0;
}

float CloudLightDensityAt(vec2 local_xz_km, float altitude_km) {
    if (!CloudInLayer(altitude_km)) return 0.0;

    float coverage = CLOUD_COVERAGE * (1.0 - rainStrength) + rainStrength;
    float distribution_floor = 1.0 - coverage;
    float inv_coverage = 1.0 / max(coverage, 1.0e-5);
    float distribution_fetch = textureLod(utex_cloud_distribution_tex,
        CloudDistributionUV(local_xz_km, CloudDistributionUvOffset()), 0.0).r;
    float distribution_density = saturate((distribution_fetch - distribution_floor) * inv_coverage);
    if (!(distribution_density < 0.001)) {
        float height_fraction = CloudHeightFraction(altitude_km);
        float fine_exposure = smoothstep(0.0, 0.5, height_fraction) * 0.6 + 0.4;
        return CloudRemapErosion(CloudBaseDensity(distribution_density, height_fraction),
            CLOUD_VORONOISE_MEAN * CLOUD_FINE_EROSION_STRENGTH * fine_exposure);
    }
    return 0.0;
}

float CloudShadowColumnOpticalDepth(vec2 distribution_xz_km, float receiver_altitude_km) {
    float coverage = CLOUD_COVERAGE * (1.0 - rainStrength) + rainStrength;
    float distribution_floor = 1.0 - coverage;
    float inv_coverage = 1.0 / max(coverage, 1.0e-5);
    float distribution_fetch = textureLod(utex_cloud_distribution_tex,
        CloudDistributionUV(distribution_xz_km, CloudDistributionUvOffset()), 0.0).r;
    float distribution_density = saturate((distribution_fetch - distribution_floor) * inv_coverage);
    return CloudColumnOpticalDepthCore(distribution_density,
        CloudHeightFraction(receiver_altitude_km));
}

#endif // LIB_CLOUD_MEDIUM_GLSL
