#ifndef LIB_CLOUD_COMMON_AIR_FADE_GLSL
#define LIB_CLOUD_COMMON_AIR_FADE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

const float CLOUD_AIR_SCALE_HEIGHT_KM = 2.54488807;
const float CLOUD_AIR_INV_H_LOG2 = 1.44269504 / CLOUD_AIR_SCALE_HEIGHT_KM;
const float CLOUD_AIR_CHAPMAN_SCALE_KM = sqrt(2.0 * ATM_PLANET_R * CLOUD_AIR_SCALE_HEIGHT_KM);
const vec3 CLOUD_AIR_EXTINCTION_KM_INV = vec3(0.05167819, 0.06770945, 0.11085885);

// Fit to four-band clear-air transport for upward rays from 0.14-0.545 km,
// with cloud bases at 0.8-2 km and cirrus at 7 km.
float CloudAirFitWeight(float camera_altitude_km) {
    return smoothstep(0.08, 0.14, camera_altitude_km) * (1.0 - smoothstep(0.545, 0.70, camera_altitude_km));
}

// Log2 correction to the ratio of sky scattering behind the layer to scattering in front.
vec3 CloudAirLogCorrection(vec3 view_dir, out float horizon, out float twilight_horizon) {
    float sun_y = u_world_sun_dir.y;
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float night = saturate(14.36 * (-sun_y - 0.019));
    float twilight = saturate(9.78 * (sun_y + 0.176)) * saturate(13.37 * (0.055 - sun_y));
    float low_sun = 1.0 / (1.0 + Pow2(11.25 * max(sun_y, 0.0) + 4.17 * min(sun_y, 0.0)));
    float sun_lobe = 1.0 / (1.0 + 3.88 * (1.0 - sun_cos));
    float moon_lobe = 1.0 / (1.0 + 3.88 * (1.0 + sun_cos));
    // Clamp the elevation terms below horizontal while retaining the actual path length.
    horizon = 1.0 / (1.0 + 17.79 * max(view_dir.y, 0.0));
    twilight_horizon = twilight * horizon;
    return vec3(0.021, 0.379, 1.178)
        + vec3(1.455, 1.645, 1.999) * low_sun
        + vec3(-0.465, -0.163, 0.132) * (sun_cos * (1.0 - 2.0 * night))
        - vec3(0.864, 0.898, 1.232) * mix(sun_lobe, moon_lobe, night)
        + vec3(4.076, 4.286, 2.599) * (twilight * sun_lobe)
        - vec3(0.617, 2.816, 4.569) * twilight_horizon
        + vec3(1.115, 0.607, 0.571) * (horizon * sun_cos);
}

vec3 CloudAirSkyFraction(vec3 air_transmittance, float view_y, vec3 log_correction) {
    vec3 front = (1.0 + 7.26 * max(view_y, 0.0)) * (1.0 - air_transmittance);
    return front / (front + air_transmittance * exp2(log_correction));
}

#if defined(VOLUMETRIC_CLOUDS)
void FitVolumetricAir(
        float camera_altitude_km,
        float entry_km,
        float view_y,
        vec3 log_correction,
        out vec3 air_transmittance,
        out vec3 sky_fraction) {
    vec3 extinction_log2 = vec3(0.10850, 0.12986, 0.17626)
        - vec3(0.02071, 0.02419, 0.03068) * camera_altitude_km
        - vec3(0.02301, 0.02678, 0.03386) * CLOUD_BASE_ALTITUDE;
    air_transmittance = exp2(-entry_km * extinction_log2);
    vec3 correction = log_correction - vec3(0.221, 0.236, 0.096) * (CLOUD_BASE_ALTITUDE - 1.4);
    sky_fraction = CloudAirSkyFraction(air_transmittance, view_y, correction);
}
#endif // defined(VOLUMETRIC_CLOUDS)

#if defined(CIRRUS)
void FitCirrusAir(
        float camera_altitude_km,
        float entry_km,
        float view_y,
        vec3 log_correction,
        float horizon,
        float twilight_horizon,
        out vec3 air_transmittance,
        out vec3 sky_fraction) {
    vec3 extinction_log2 = vec3(0.02557, 0.03272, 0.05125)
        - vec3(0.01064, 0.01238, 0.01582) * camera_altitude_km
        + vec3(0.00110, 0.00142, 0.00153) * Pow2(entry_km * 0.01);
    air_transmittance = exp2(-entry_km * extinction_log2);
    vec3 correction = log_correction - vec3(1.466, 1.343, 1.103)
        + vec3(1.626, 1.757, 2.158) * horizon
        + vec3(1.858, 2.839, 2.978) * twilight_horizon;
    sky_fraction = CloudAirSkyFraction(air_transmittance, view_y, correction);
}
#endif // defined(CIRRUS)

float ChapmanTail(float axis_km, float altitude_km) {
    float x = abs(axis_km) / CLOUD_AIR_CHAPMAN_SCALE_KM;
    return exp2(-altitude_km * CLOUD_AIR_INV_H_LOG2) / (x + sqrt(x * x + 1.27323954));
}

vec3 ChapmanCloudTransmittance(
        float camera_axis,
        float camera_altitude_km,
        float camera_tail,
        float distance_km,
        float surface_altitude_km) {
    float surface_axis = camera_axis + distance_km;
    float surface_tail = ChapmanTail(surface_axis, surface_altitude_km);
    float column = abs(camera_tail - surface_tail);
    if (camera_axis < 0.0 && surface_axis > 0.0) {
        float tangent_altitude = max(camera_altitude_km - camera_axis * camera_axis / (2.0 * ATM_PLANET_R), 0.0);
        column = 1.77245385 * exp2(-tangent_altitude * CLOUD_AIR_INV_H_LOG2) - camera_tail - surface_tail;
    }
    // The Chapman tail shape is dimensionless; the scale length converts it to kilometers.
    column *= CLOUD_AIR_CHAPMAN_SCALE_KM;
    return exp2(-max(column, 0.0) * (CLOUD_AIR_EXTINCTION_KM_INV * 1.44269504));
}

#endif // LIB_CLOUD_COMMON_AIR_FADE_GLSL
