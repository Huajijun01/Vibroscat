#ifndef LIB_ATMOSPHERE_END_SKY_GLSL
#define LIB_ATMOSPHERE_END_SKY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/celestial.glsl"
#include "/lib/atmosphere/end_frame.glsl"
#include "/lib/atmosphere/sky_lut.glsl"
#include "/lib/atmosphere/spectral.glsl"
#include "/lib/atmosphere/transmittance.glsl"

// Camera-to-space transmittance; the End table is indexed by elevation only.
vec4 EndViewTransmittance(vec3 world_dir) {
    float radius_km = ATM_PLANET_R + EndCameraAltitudeKm();
    float horizon = -acos(ATM_PLANET_R / radius_km);
    return asin(world_dir.y) <= horizon ? vec4(0.0)
        : SampleTransmittance(utex_end_transmittance, radius_km, radius_km * radius_km, world_dir.y);
}

// Per-frame sky-view LUT in-scatter; the table is relative-azimuth indexed, so the
// world-frame key direction addresses it directly.
vec3 EndSkyInscatter(vec3 world_dir) {
    return textureLod(usam_skylut, SkyLUTUV(world_dir, WorldLightDir()), 0.0).rgb;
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
    return LogLuv32ToLinear(SampleStarMapFastBicubic(utex_end_sky, uv))
        * TransmittanceToLinearSRGB(view_transmittance, vec4(1.0)) * END_SKY_INTENSITY;
}

// Low-resolution panorama for the environment bake, matching RenderEndStarMap.
vec3 RenderEndStarMapGlow(vec3 world_dir, vec4 view_transmittance) {
    vec2 uv = StarMapEquirectUV(EndStarMapDirection(world_dir));
    return LogLuv32ToLinear(SampleStarMapLowresBspline(utex_end_sky_lowres, uv))
        * TransmittanceToLinearSRGB(view_transmittance, vec4(1.0)) * END_SKY_INTENSITY;
}

#endif // LIB_ATMOSPHERE_END_SKY_GLSL
