#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// Longest chord through the shell: the horizontal ray from the surface.
const float CLOUD_HORIZON_CHORD_KM = sqrt(CLOUD_TOP_ALTITUDE * (2.0 * ATM_PLANET_R + CLOUD_TOP_ALTITUDE))
    - sqrt(CLOUD_BASE_ALTITUDE * (2.0 * ATM_PLANET_R + CLOUD_BASE_ALTITUDE));

float CloudHeightFraction(float altitude_km) {
    return saturate((altitude_km - CLOUD_BASE_ALTITUDE) / (CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE));
}

bool CloudShellInterval(float camera_radius_km, vec3 direction_world, out float march_start_km, out float march_end_km
) {
    float inner_radius = ATM_PLANET_R + CLOUD_BASE_ALTITUDE;
    float outer_radius = ATM_PLANET_R + CLOUD_TOP_ALTITUDE;
    // Every caller passes the +y-pinned atmosphere camera, so the origin terms are
    // the scalars r * direction_world.y and r * r, bit-identical to the vector dot
    // products they replace; b and origin_r2 still stay shared across the three solves.
    float b = 2.0 * camera_radius_km * direction_world.y;
    float origin_r2 = camera_radius_km * camera_radius_km;

    float outer_c = origin_r2 - outer_radius * outer_radius;
    float outer_discriminant = b * b - 4.0 * outer_c;
    if (outer_discriminant <= 0.0) {
        return false;
    }
    float outer_root = sqrt(outer_discriminant);
    float outer_near = 0.5 * (-b - outer_root);
    float outer_far = 0.5 * (-b + outer_root);
    march_start_km = max(outer_near, 0.0);
    march_end_km = outer_far;

    float inner_r2 = inner_radius * inner_radius;
    float inner_c = origin_r2 - inner_r2;
    float inner_discriminant = b * b - 4.0 * inner_c;
    if (inner_discriminant > 0.0) {
        float inner_root = sqrt(inner_discriminant);
        float inner_near = 0.5 * (-b - inner_root);
        float inner_far = 0.5 * (-b + inner_root);
        if (origin_r2 < inner_r2) {
            march_start_km = max(march_start_km, inner_far);
        } else if (inner_near > march_start_km) {
            march_end_km = min(march_end_km, inner_near);
        }
    }

    float ground_c = origin_r2 - ATM_PLANET_R * ATM_PLANET_R;
    float ground_discriminant = b * b - 4.0 * ground_c;
    if (ground_discriminant > 0.0) {
        float ground_root = sqrt(ground_discriminant);
        float ground_near = 0.5 * (-b - ground_root);
        float ground_far = 0.5 * (-b + ground_root);
        if (ground_near > 0.0) {
            march_end_km = min(march_end_km, ground_near);
        }
    }

    return march_end_km > march_start_km + 1.0e-5;
}

float CloudDistanceToShellExit(vec3 position_km, vec3 direction_world) {
    float b = 2.0 * dot(position_km, direction_world);
    float origin_r2 = dot(position_km, position_km);
    float outer_radius = ATM_PLANET_R + CLOUD_TOP_ALTITUDE;
    float outer_c = origin_r2 - outer_radius * outer_radius;
    float outer_discriminant = b * b - 4.0 * outer_c;
    if (outer_discriminant <= 0.0) {
        return 0.0;
    }
    float outer_root = sqrt(outer_discriminant);
    float outer_far = 0.5 * (-b + outer_root);
    float distance_to_exit = max(outer_far, 0.0);

    float inner_radius = ATM_PLANET_R + CLOUD_BASE_ALTITUDE;
    float inner_c = origin_r2 - inner_radius * inner_radius;
    float inner_discriminant = b * b - 4.0 * inner_c;
    if (inner_discriminant > 0.0) {
        float inner_root = sqrt(inner_discriminant);
        float inner_near = 0.5 * (-b - inner_root);
        if (inner_near > 1.0e-5) {
            distance_to_exit = min(distance_to_exit, inner_near);
        }
    }
    return distance_to_exit;
}

// View steps interpolate linearly in chord from the smaller slider at one layer
// thickness to the larger one at the horizon chord.
int CloudStepCountForChord(float chord_km) {
    float thickness_km = CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE;
    float ramp = saturate((chord_km - thickness_km) / (CLOUD_HORIZON_CHORD_KM - thickness_km));
    int low = min(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS);
    int high = max(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS);
    return low + int(ramp * float(high - low) + 0.5);
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL
