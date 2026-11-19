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

// Half-discriminant form: bit-identical to the doubled form because every eliminated factor is a
// power of two (RN(4x)=4*RN(x), sqrt(4x)=2*sqrt(x)); keep the unscaled comparison thresholds.
bool RayIntersectSphere(vec3 origin, vec3 dir, float radius, out float t0, out float t1) {
    float b = dot(origin, dir);
    float c = dot(origin, origin) - radius * radius;
    float discriminant = b * b - c;
    if (discriminant <= 0.0) return false;

    float root = sqrt(discriminant);
    t0 = -b - root;
    t1 = -b + root;
    return true;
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

#endif // LIB_ATMOSPHERE_ATMOSPHERE_GEOMETRY_GLSL
