#ifndef LIB_ATMOSPHERE_ATMOSPHERE_GEOMETRY_GLSL
#define LIB_ATMOSPHERE_ATMOSPHERE_GEOMETRY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"

// Shared kilometer-space geometry contract for atmosphere and volumetric media.
#if defined(WORLD_END)
const float ATM_PLANET_R = 3800.0;
const float ATM_ATMO_R = 3980.0;
#else
const float ATM_PLANET_R = 6360.0;
const float ATM_ATMO_R = 6480.0;
#endif
const float ATM_PLANET_R2 = ATM_PLANET_R * ATM_PLANET_R;
const float ATM_ATMO_R2 = ATM_ATMO_R * ATM_ATMO_R;
const float ATM_H = sqrt(ATM_ATMO_R2 - ATM_PLANET_R2);
const float ATM_RCP_H = 1.0 / ATM_H;
const float ATM_ATMO_MINUS_P = ATM_ATMO_R - ATM_PLANET_R;

// The embedded response spans 0.1 to 100 km; the void retains the surface profile.
float AtmosphereCameraAltitudeKm() {
#if defined(WORLD_END)
    return clamp(0.1 + cameraPosition.y * 0.001, 0.1, 100.0);
#else
    return u_cam_altitude;
#endif
}

float AtmosphereCameraRadiusKm() {
#if defined(WORLD_END)
    return ATM_PLANET_R + AtmosphereCameraAltitudeKm();
#else
    return u_camera_radius_km;
#endif
}

float AtmosphereCameraRadiusSquaredKm2() {
#if defined(WORLD_END)
    float radius_km = AtmosphereCameraRadiusKm();
    return radius_km * radius_km;
#else
    return u_camera_radius_sq;
#endif
}

float AtmosphereSkyLutHorizonTheta() {
#if defined(WORLD_END)
    return asin(ATM_PLANET_R / AtmosphereCameraRadiusKm()) - PI * 0.5;
#else
    return u_sky_lut_horizon_theta;
#endif
}

// Atmosphere kilometer space: planet-centered, +Y up, |pos| = ATM_PLANET_R + camera altitude.
vec3 AtmosphereCameraPosition() {
#if defined(WORLD_END)
    return vec3(0.0, AtmosphereCameraRadiusKm(), 0.0);
#else
    return u_atmosphere_camera_pos;
#endif
}

// Caller passes r2 = dot(origin, origin); occluded when the near root exceeds its epsilon.
bool PlanetHorizonOccluded(vec3 origin, float origin_r2, vec3 dir, float planet_r2) {
    float b = dot(origin, dir);
    float c = origin_r2 - planet_r2;
    float discriminant = b * b - c;
    if (discriminant <= 0.0) return false;

    float ground_near = -b - sqrt(discriminant);
    return ground_near > 1.0e-5;
}

// Camera-origin form of PlanetHorizonOccluded: the atmosphere camera is pinned to the
// +y axis (u_atmosphere_camera_pos), so the origin terms collapse to r * dir.y and
// r * r bit-identically to the vector dot products they replace.
bool CameraHorizonOccluded(vec3 direction_world) {
    float camera_radius_km = AtmosphereCameraRadiusKm();
    float b = camera_radius_km * direction_world.y;
    float camera_r2 = camera_radius_km * camera_radius_km;
    float discriminant = b * b - (camera_r2 - ATM_PLANET_R2);
    return discriminant > 0.0 && -b - sqrt(discriminant) > 1.0e-5;
}

#endif // LIB_ATMOSPHERE_ATMOSPHERE_GEOMETRY_GLSL
