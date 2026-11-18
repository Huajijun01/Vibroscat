#ifndef LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL
#define LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/sky_lut.glsl"
#include "/lib/atmosphere/transmittance.glsl"

// Camera-to-space transmittance along an End sky-frame direction.
vec4 EndViewTransmittance(vec3 direction) {
    float radius_km = ATM_PLANET_R + EndCameraAltitudeKm();
    float horizon = -acos(ATM_PLANET_R / radius_km);
    return asin(direction.y) <= horizon ? vec4(0.0)
        : SampleTransmittance(utex_end_transmittance, radius_km, radius_km * radius_km, direction.y);
}

// Per-frame sky-view LUT in-scatter; in the End sky frame +X is the light azimuth,
// so relative azimuth to vec3(1, 0, 0) equals the world-frame relative azimuth to the key.
vec3 EndSkyInscatter(vec3 sky_frame_dir) {
    return textureLod(usam_skylut, SkyLUTUV(sky_frame_dir, vec3(1.0, 0.0, 0.0)), 0.0).rgb;
}

#endif // LIB_ATMOSPHERE_END_ATMOSPHERE_GLSL
