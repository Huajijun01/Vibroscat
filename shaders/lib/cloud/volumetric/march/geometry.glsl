#ifndef LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL
#define LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// Reference chord for a horizontal ray at the planet surface.
const float CLOUD_HORIZON_CHORD_KM = sqrt(CLOUD_TOP_ALTITUDE * (2.0 * ATM_PLANET_R + CLOUD_TOP_ALTITUDE))
    - sqrt(CLOUD_BASE_ALTITUDE * (2.0 * ATM_PLANET_R + CLOUD_BASE_ALTITUDE));

float CloudHeightFraction(float altitude_km) {
    return saturate((altitude_km - CLOUD_BASE_ALTITUDE) / (CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE));
}

// 1 below the cloud base, 0 at or above the cloud top.
float CloudCameraFade() {
    return 1.0 - CloudHeightFraction(AtmosphereCameraAltitudeKm());
}

bool CloudShellInterval(float camera_radius_km, vec3 direction_world, out float march_start_km, out float march_end_km) {
    float inner_radius = ATM_PLANET_R + CLOUD_BASE_ALTITUDE;
    float outer_radius = ATM_PLANET_R + CLOUD_TOP_ALTITUDE;
    // Every caller passes the +y-pinned atmosphere camera, so the origin terms are
    // the scalars r * direction_world.y and r * r, bit-identical to the vector dot
    // products they replace; b and origin_r2 still stay shared across the three solves.
    float b = 2.0 * camera_radius_km * direction_world.y;
    float origin_r2 = camera_radius_km * camera_radius_km;

    float outer_c = origin_r2 - outer_radius * outer_radius;
    float outer_near;
    float outer_far;
    if (!SphereRootsScaled(b, outer_c, outer_near, outer_far)) {
        return false;
    }
    march_start_km = max(outer_near, 0.0);
    march_end_km = outer_far;

    float inner_r2 = inner_radius * inner_radius;
    float inner_c = origin_r2 - inner_r2;
    float inner_near;
    float inner_far;
    if (SphereRootsScaled(b, inner_c, inner_near, inner_far)) {
        if (origin_r2 < inner_r2) {
            march_start_km = max(march_start_km, inner_far);
        } else if (inner_near > march_start_km) {
            march_end_km = min(march_end_km, inner_near);
        }
    }

    float ground_c = origin_r2 - ATM_PLANET_R * ATM_PLANET_R;
    float ground_near;
    if (SphereNearRootScaled(b, ground_c, ground_near)) {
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
    float outer_far;
    if (!SphereFarRootScaled(b, outer_c, outer_far)) {
        return 0.0;
    }
    float distance_to_exit = max(outer_far, 0.0);

    float inner_radius = ATM_PLANET_R + CLOUD_BASE_ALTITUDE;
    float inner_c = origin_r2 - inner_radius * inner_radius;
    float inner_near;
    if (SphereNearRootScaled(b, inner_c, inner_near)) {
        if (inner_near > 1.0e-5) {
            distance_to_exit = min(distance_to_exit, inner_near);
        }
    }
    return distance_to_exit;
}

int CloudStepCountForChord(float chord_km) {
    // At 0.2 km with the default layer, keep the short-ray budget above 14.3 degrees
    // and reach the upper budget at 3.2 degrees of elevation.
    const float long_chord_slope = 3.0;
    const float long_chord_offset = 0.15;
    float thickness_km = CLOUD_TOP_ALTITUDE - CLOUD_BASE_ALTITUDE;
    float ramp = saturate((chord_km - thickness_km) / (CLOUD_HORIZON_CHORD_KM - thickness_km));
    ramp = clamp(long_chord_slope * ramp - long_chord_offset, ramp, 1.0);
    int low = min(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS);
    int high = max(CLOUD_VIEW_MIN_STEPS, CLOUD_VIEW_MAX_STEPS);
    return low + int(ramp * float(high - low) + 0.5);
}

#endif // LIB_CLOUD_VOLUMETRIC_MARCH_GEOMETRY_GLSL
