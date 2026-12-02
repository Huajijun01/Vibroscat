#ifndef LIB_ATMOSPHERE_LIGHT_SKY_LIGHT_GLSL
#define LIB_ATMOSPHERE_LIGHT_SKY_LIGHT_GLSL

// Environment irradiance: cosine-convolved radiance SH.

#include "/lib/contract/settings.glsl"
#include "/lib/contract/ssbo/sky_light_data.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"

const float SH_Y0  = 0.282095;
const float SH_Y1  = 0.488603;
const float SH_Y20 = 0.315392;
const float SH_Y21 = 1.092548;
const float SH_Y22 = 0.546274;

// Irradiance convolution A_l (Ramamoorthi 2001, orthonormal SH)
const float SH_A0 = 3.141593;
const float SH_A1 = 2.094395;
const float SH_A2 = 0.785398;

// Unnormalized world-space direction moment and scalar mass; no SH_A convolution.
vec3 EvalSkyRadianceL01Moments(float mass, vec3 direction_moment_world) {
    vec4 basis = vec4(SH_Y0 * mass, SH_Y1 * direction_moment_world.yzx);
    return vec3(dot(sky_sh_r0, basis), dot(sky_sh_g0, basis), dot(sky_sh_b0, basis));
}

void SkySHBasisL1(vec3 direction, out vec3 basis_l1) {
    basis_l1 = SH_Y1 * direction.yzx;
}

void SkySHBasisL2(vec3 direction, out vec4 basis_l2, out float basis_l22) {
    basis_l2 = vec4(SH_Y20 * (3.0 * direction.y * direction.y - 1.0), SH_Y21 * direction.y * direction.z, SH_Y21 * direction.x * direction.z, SH_Y21 * direction.x * direction.y);
    basis_l22 = SH_Y22 * (direction.x * direction.x - direction.z * direction.z);
}

// Coefficients are world-frame in every dimension; all nine terms contribute.
vec3 EvalSkyLight(vec3 normal_world) {
    vec3 basis_l1;
    vec4 basis_l2;
    float basis_l22;
    SkySHBasisL1(normal_world, basis_l1);
    SkySHBasisL2(normal_world, basis_l2, basis_l22);

    vec3 irradiance = vec3(dot(sky_sh_r0, vec4(SH_Y0 * SH_A0, basis_l1 * SH_A1))
      + dot(sky_sh_r1, basis_l2 * SH_A2) + sky_sh_r2.x * basis_l22 * SH_A2,
        dot(sky_sh_g0, vec4(SH_Y0 * SH_A0, basis_l1 * SH_A1))
      + dot(sky_sh_g1, basis_l2 * SH_A2) + sky_sh_g2.x * basis_l22 * SH_A2,
        dot(sky_sh_b0, vec4(SH_Y0 * SH_A0, basis_l1 * SH_A1))
      + dot(sky_sh_b1, basis_l2 * SH_A2) + sky_sh_b2.x * basis_l22 * SH_A2);

    return max(irradiance, 0.0);
}

// L2 band alone for the directional sky-visibility path, scaled by the cosine-weighted blocked
// fraction. No clamp here; the receiver clamps the composed result once.
vec3 EvalSkyLightL2(vec3 normal_world) {
    vec4 basis_l2;
    float basis_l22;
    SkySHBasisL2(normal_world, basis_l2, basis_l22);
    return SH_A2 * vec3(
        dot(sky_sh_r1, basis_l2) + sky_sh_r2.x * basis_l22,
        dot(sky_sh_g1, basis_l2) + sky_sh_g2.x * basis_l22,
        dot(sky_sh_b1, basis_l2) + sky_sh_b2.x * basis_l22);
}

// Spherical-average irradiance for direction-independent consumers (cloud fill, multi-scatter fog).
vec3 EvalSkyLightAverage() {
    return max(vec3(sky_sh_r0.x, sky_sh_g0.x, sky_sh_b0.x) * (SH_Y0 * SH_A0), vec3(0.0));
}

#endif // LIB_ATMOSPHERE_LIGHT_SKY_LIGHT_GLSL
