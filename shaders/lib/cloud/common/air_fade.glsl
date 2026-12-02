#ifndef LIB_CLOUD_COMMON_AIR_FADE_GLSL
#define LIB_CLOUD_COMMON_AIR_FADE_GLSL

#include "/lib/atmosphere/atmosphere_geometry.glsl"

const float CLOUD_AIR_SCALE_HEIGHT_KM = 2.54488807;
const float CLOUD_AIR_INV_H_LOG2 = 1.44269504 / CLOUD_AIR_SCALE_HEIGHT_KM;
const float CLOUD_AIR_CHAPMAN_SCALE_KM = sqrt(2.0 * ATM_PLANET_R * CLOUD_AIR_SCALE_HEIGHT_KM);
const vec3 CLOUD_AIR_EXTINCTION_KM_INV = vec3(0.05167819, 0.06770945, 0.11085885);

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
