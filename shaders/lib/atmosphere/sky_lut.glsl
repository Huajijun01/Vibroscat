#ifndef LIB_ATMOSPHERE_SKY_LUT_GLSL
#define LIB_ATMOSPHERE_SKY_LUT_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

#define SKY_LUT_W  128
#define SKY_LUT_H  128
#define SKY_LUT_SKY 96
#define SKY_LUT_GND 32
#define SKY_LUT_N  16384
#define SKY_LUT_RCP_W (1.0 / float(SKY_LUT_W))
#define SKY_LUT_RCP_H (1.0 / float(SKY_LUT_H))

vec2 SkyLUTUV(vec3 view_dir, vec3 sun_dir, float horizon_theta) {
    float theta = asin(view_dir.y);
    float v = 0.0;
    if (theta >= horizon_theta) {
        float t = (theta - horizon_theta) / (PI * 0.5 - horizon_theta);
        v = sqrt(t) * float(SKY_LUT_SKY - 1) + float(SKY_LUT_GND) + 0.5;
    } else {
        float t = (horizon_theta - theta) / (PI * 0.5 + horizon_theta);
        v = float(SKY_LUT_GND) - 0.5 - sqrt(sqrt(t)) * float(SKY_LUT_GND - 1);
    }
    float cos_phi = clamp(dot(view_dir.xz, sun_dir.xz)
        * inversesqrt(max(dot(view_dir.xz, view_dir.xz) * dot(sun_dir.xz, sun_dir.xz), 1e-5)), -0.99999, 0.99999);
    float u = (asin(cos_phi) / PI + 0.5) * float(SKY_LUT_W - 1) + 0.5;
    return vec2(u * SKY_LUT_RCP_W, v * SKY_LUT_RCP_H);
}

// Reference direction the LUT is baked against; the bake (sky.compute) and every
// reader must address it through this same contract and horizon.
vec3 SkyLutReferenceWorldDir() {
#if defined(WORLD_END)
    return WorldLightDir();
#else
    return u_world_sun_dir;
#endif
}

vec2 SkyLutLookupUV(vec3 direction_world) {
    return SkyLUTUV(direction_world, SkyLutReferenceWorldDir(), AtmosphereSkyLutHorizonTheta());
}

// Clear-air in-scatter only; requires an atmosphere LUT producer, never call in Nether.
vec3 SampleClearSkyInscatter(vec3 direction_world) {
    return textureLod(usam_skylut, SkyLutLookupUV(direction_world), 0.0).rgb;
}

vec3 SampleClearSkyInscatterLod0(vec3 direction_world) {
    return textureLod(usam_skylut, SkyLutLookupUV(direction_world), 0.0).rgb;
}

#endif // LIB_ATMOSPHERE_SKY_LUT_GLSL
