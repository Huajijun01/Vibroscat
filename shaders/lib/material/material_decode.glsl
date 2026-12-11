#ifndef LIB_MATERIAL_MATERIAL_DECODE_GLSL
#define LIB_MATERIAL_MATERIAL_DECODE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Specular channels follow MATERIAL_FORMAT (contract/settings.glsl): both store smoothness
// in R and the F0/metalness byte in G. LabPBR: R perceptual (roughness = 1 - R), B aux
// (porosity/SSS), A emission (255 = none). oldPBR: R smoothness, G continuous metalness,
// B emission, A reserved.
const int MATERIAL_END_PORTAL = 1;

float LabPBREmission(float encoded) {
    float value = floor(encoded * 255.0 + 0.5);
    return value >= 255.0 ? 0.0 : value / 254.0;
}

// Returns vec3(perceptual_roughness, specular_selector, emission); the channel
// order matches the packed surface material of the deferred gbuffer. B is decoded
// separately as the aux byte (DecodeSSSAmount).
vec3 DecodeSpecularTexel(vec4 spec) {
    float perceptual_roughness = 1.0 - spec.r;
    float specular_selector = spec.g;
#if MATERIAL_FORMAT == 0
    float emission = LabPBREmission(spec.a);
#else
    float emission = spec.b;
#endif // MATERIAL_FORMAT == 0
    return vec3(perceptual_roughness, specular_selector, emission);
}

// LabPBR B -> SSS amount: 0..64 is porosity, 65..255 is SSS.
float DecodeSSSAmount(float aux) {
    float value = floor(aux * 255.0 + 0.5);
    return value < 65.0 ? 0.0 : (value - 65.0) / 190.0;
}

// LabPBR B -> porosity amount: bytes 0..64, 64 = fully porous. Bytes 65..255 are SSS.
float DecodePorosity(float aux) {
    float value = floor(aux * 255.0 + 0.5);
    return value <= 64.0 ? value / 64.0 : 0.0;
}

// LabPBR normals: XY remapped [0,1] -> [-1,1], Z reconstructed positive. oldPBR: full RGB,
// which bilinear filtering can shorten below unit length, hence the renormalize.
vec3 DecodeMaterialNormal(vec3 packed_normal) {
#if MATERIAL_FORMAT == 0
    vec2 xy = packed_normal.xy * 2.0 - 1.0;
    return vec3(xy, sqrt(saturate(1.0 - dot(xy, xy))));
#else
    return normalize(packed_normal * 2.0 - 1.0);
#endif // MATERIAL_FORMAT == 0
}

#endif // LIB_MATERIAL_MATERIAL_DECODE_GLSL
