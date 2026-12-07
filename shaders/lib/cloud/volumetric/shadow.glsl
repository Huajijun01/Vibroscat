#ifndef LIB_CLOUD_VOLUMETRIC_SHADOW_GLSL
#define LIB_CLOUD_VOLUMETRIC_SHADOW_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/volumetric/march/geometry.glsl"
#include "/lib/cloud/volumetric/march/density.glsl"

#if defined(CLOUD_SHADOW_ACTIVE)

// Sines of 5 and 18 degrees; the flat column fades out before its projected footprint becomes unbounded.
const float CLOUD_SHADOW_FADE_LOW = 0.08715574;
const float CLOUD_SHADOW_FADE_HIGH = 0.30901699;
const float CLOUD_SHADOW_COLUMN_HEIGHT = 0.3;

// Camera-relative world position in meters.
float CloudShadowTransmittance(vec3 world_pos) {
    float sun_elevation = u_world_sun_dir.y;
    float altitude_km = AtmosphereCameraAltitudeKm() + world_pos.y * 0.001;
    if (sun_elevation <= CLOUD_SHADOW_FADE_LOW || altitude_km >= CLOUD_TOP_ALTITUDE) return 1.0;

    float column_base_km = max(altitude_km, CLOUD_BASE_ALTITUDE);
    float sample_altitude_km = mix(column_base_km, CLOUD_TOP_ALTITUDE, CLOUD_SHADOW_COLUMN_HEIGHT);
    float light_distance_km = (sample_altitude_km - altitude_km) / sun_elevation;
    vec2 sample_xz_km = world_pos.xz * 0.001 + u_world_sun_dir.xz * light_distance_km;
    // Receiver altitude drives the height profile; the distribution XZ is the light-projected sample.
    float optical_depth = CloudShadowColumnOpticalDepth(sample_xz_km, 0.0) / sun_elevation;
    float shadow_weight = smoothstep(CLOUD_SHADOW_FADE_LOW, CLOUD_SHADOW_FADE_HIGH, sun_elevation);
    return mix(1.0, exp(-optical_depth), shadow_weight);
}

#endif // defined(CLOUD_SHADOW_ACTIVE)

// Only dimensions with a shadow pass compile these; the Nether has none. Positions are
// camera-relative world space.
#if defined(DIM_OVERWORLD_OR_END)
float ApplyForwardCloudShadow(float visibility, vec3 surface_world_pos) {
#if defined(CLOUD_SHADOW_ACTIVE)
    return visibility * CloudShadowTransmittance(surface_world_pos);
#else
    return visibility;
#endif // defined(CLOUD_SHADOW_ACTIVE)
}

float SampleForwardShadowPCF(vec3 shadow_proj, vec3 surface_world_pos) {
    return ApplyForwardCloudShadow(textureLod(shadowtex1, shadow_proj, 0.0), surface_world_pos);
}
#endif // defined(DIM_OVERWORLD_OR_END)

#endif // LIB_CLOUD_VOLUMETRIC_SHADOW_GLSL
