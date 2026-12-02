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
    basis_l2 = vec4(SH_Y20 * (3.0 * direction.y * direction.y - 1.0),
        SH_Y21 * direction.y * direction.z, SH_Y21 * direction.x * direction.z,
        SH_Y21 * direction.x * direction.y);
    basis_l22 = SH_Y22 * (direction.x * direction.x - direction.z * direction.z);
}

// Roughness-aware SH specular convolution: normalized Phong zonal kernel via the usual
// perceptual-roughness-to-Phong exponent approximation.
vec3 EvalSkyRadiance(vec3 direction, float perceptual_roughness) {
    if (dot(direction, direction) < 1e-8) return vec3(0.0);
    vec3 unit_direction = normalize(direction);
    float roughness_squared = max(perceptual_roughness * perceptual_roughness, 1e-3);
    float phong_exponent = max(2.0 / roughness_squared - 2.0, 0.0);
    float sh_l1_weight = (phong_exponent + 1.0) / (phong_exponent + 2.0);
    // 0.5*(p+1)*(3/(p+3) - 1/(p+1)) collapses algebraically to p/(p+3).
    float sh_l2_weight = phong_exponent / (phong_exponent + 3.0);
    vec3 basis_l1;
    vec4 basis_l2;
    float basis_l22;
    SkySHBasisL1(unit_direction, basis_l1);
    SkySHBasisL2(unit_direction, basis_l2, basis_l22);
    basis_l1 *= sh_l1_weight;
    basis_l2 *= sh_l2_weight;
    basis_l22 *= sh_l2_weight;

    vec3 radiance = vec3(
        dot(sky_sh_r0, vec4(SH_Y0, basis_l1))
      + dot(sky_sh_r1, basis_l2)
      + sky_sh_r2.x * basis_l22,
        dot(sky_sh_g0, vec4(SH_Y0, basis_l1))
      + dot(sky_sh_g1, basis_l2)
      + sky_sh_g2.x * basis_l22,
        dot(sky_sh_b0, vec4(SH_Y0, basis_l1))
      + dot(sky_sh_b1, basis_l2)
      + sky_sh_b2.x * basis_l22);
    // Floor at the spherical average so truncated-SH negative lobes cannot darken reflections.
    vec3 sh_average = max(
        vec3(sky_sh_r0.x, sky_sh_g0.x, sky_sh_b0.x) * SH_Y0,
        vec3(0.0));
    return max(radiance, sh_average);
}

// Zero-roughness overload; deferred specular shading should pass material roughness.
vec3 EvalSkyRadiance(vec3 direction) {
    return EvalSkyRadiance(direction, 0.0);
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
