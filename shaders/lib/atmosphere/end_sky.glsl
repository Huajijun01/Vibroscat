#ifndef LIB_ATMOSPHERE_END_SKY_GLSL
#define LIB_ATMOSPHERE_END_SKY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/celestial.glsl"
#include "/lib/atmosphere/spectral.glsl"
#include "/lib/atmosphere/transmittance.glsl"
#include "/lib/color/spaces.glsl"

vec3 EndHorizontalLightDirection() {
    vec2 horizontal_light = WorldLightDir().xz;
    // A zenith source has no horizontal azimuth; use the native shadow Y axis for that frame.
    if (dot(horizontal_light, horizontal_light) == 0.0) horizontal_light = -shadowModelViewInverse[1].xz;
    return normalize(vec3(horizontal_light.x, 0.0, horizontal_light.y));
}

vec3 WorldToEndSkyFrame(vec3 world_dir) {
    vec3 forward_world = EndHorizontalLightDirection();
    vec3 right_world = cross(forward_world, vec3(0.0, 1.0, 0.0));
    return vec3(dot(world_dir, forward_world), world_dir.y, dot(world_dir, right_world));
}

float EndLightElevation() {
    return asin(WorldLightDir().y);
}

// Camera-to-space transmittance; the End table is indexed by elevation only.
vec4 EndViewTransmittance(vec3 world_dir) {
    float radius_km = AtmosphereCameraRadiusKm();
    float horizon = -acos(ATM_PLANET_R / radius_km);
    return asin(world_dir.y) <= horizon ? vec4(0.0)
        : SampleTransmittance(utex_end_transmittance, radius_km, radius_km * radius_km, world_dir.y);
}

// World direction into the baked panorama's labeling: the elevation alignment
// pins the light to the map +x axis; drifting the (y, z) pair spins the panorama
// around that axis while transmittance and in-scatter stay on the unrotated frame.
vec3 EndStarMapDirection(vec3 world_dir) {
    vec3 sky_frame_dir = WorldToEndSkyFrame(world_dir);
    float elevation = EndLightElevation();
    float c = cos(elevation);
    float s = sin(elevation);
    vec3 map_dir = vec3(c * sky_frame_dir.x + s * sky_frame_dir.y,
        -s * sky_frame_dir.x + c * sky_frame_dir.y, sky_frame_dir.z);
    float drift_angle = radians(END_SKY_DRIFT_SPEED) * frameTimeCounter;
    float drift_cos = cos(drift_angle);
    float drift_sin = sin(drift_angle);
    return vec3(map_dir.x, drift_cos * map_dir.y - drift_sin * map_dir.z,
        drift_sin * map_dir.y + drift_cos * map_dir.z);
}

vec3 RenderEndStarMap(vec3 world_dir, vec4 view_transmittance) {
    vec2 uv = StarMapEquirectUV(EndStarMapDirection(world_dir));
    return LINEAR_REC709_TO_REC2020 * LogLuv32ToLinear(SampleStarMapFiltered(utex_end_sky, uv))
        * TransmittanceToLinearRec2020(view_transmittance, vec4(1.0)) * END_SKY_INTENSITY;
}

// Low-resolution panorama for the environment bake, matching RenderEndStarMap.
vec3 RenderEndStarMapGlow(vec3 world_dir, vec4 view_transmittance) {
    vec2 uv = StarMapEquirectUV(EndStarMapDirection(world_dir));
    return LINEAR_REC709_TO_REC2020 * LogLuv32ToLinear(textureLod(utex_end_sky_lowres, uv, 0.0))
        * TransmittanceToLinearRec2020(view_transmittance, vec4(1.0)) * END_SKY_INTENSITY;
}

#endif // LIB_ATMOSPHERE_END_SKY_GLSL
