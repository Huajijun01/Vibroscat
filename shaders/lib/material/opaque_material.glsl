#ifndef LIB_MATERIAL_OPAQUE_MATERIAL_GLSL
#define LIB_MATERIAL_OPAQUE_MATERIAL_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Specular channels follow MATERIAL_FORMAT (contract/settings.glsl): both store smoothness
// in R and the F0/metalness byte in G. LabPBR: R perceptual (roughness = 1 - R), B auxiliary,
// A emission (255 = none). oldPBR: R smoothness, G continuous metalness, B emission, A reserved.
// materialID (assigned in block.properties): 0 no property, 1 end portal, 16-23
// translucent, 32-63 plants (one fused SSS/wind enum), 64 opaque hand via entityId,
// >= 256 built-in PBR only (rewritten to 0 before the deferred ID write).

const int MATERIAL_END_PORTAL = 1;

float LabPBREmission(float encoded) {
    float value = floor(encoded * 255.0 + 0.5);
    return value >= 255.0 ? 0.0 : value / 254.0;
}

// Returns vec3(perceptual_roughness, specular_selector, emission); the channel
// order matches the packed surface material of the deferred gbuffer.
vec3 DecodeOpaqueMaterial(vec4 spec) {
    float perceptual_roughness = 1.0 - spec.r;
    float specular_selector = spec.g;
#if MATERIAL_FORMAT == 0
    float emission = LabPBREmission(spec.a);
#else
    float emission = spec.b;
#endif // MATERIAL_FORMAT == 0
    return vec3(perceptual_roughness, specular_selector, emission);
}

void ResolveOpaquePBR(vec3 albedo, float roughness, float selector, out vec3 f0, out float alpha, out float diffuse_weight) {
    float selector_byte = floor(selector * 255.0 + 0.5);
    alpha = max(roughness * roughness, 0.002);
#if MATERIAL_FORMAT == 0
    bool metal = selector_byte >= 230.0;
    f0 = metal ? albedo : vec3(selector_byte / 255.0);
    diffuse_weight = metal ? 0.0 : 1.0;
#else
    f0 = mix(vec3(0.04), albedo, selector);
    diffuse_weight = 1.0 - selector;
#endif // MATERIAL_FORMAT == 0
}

// Empirical plant tissue amounts, consumed only by the SHADOW_SSS plant
// path. Classes are 32-63 in block.properties.
float PlantTransmissionPrior(int id) {
    if (id == 32 || id == 33 || id == 34 || id == 35) return 0.35;
    if (id == 38 || (id >= 41 && id <= 44) || id == 53 || id == 54) return 0.30;
    if (id == 39 || id == 45 || (id >= 55 && id <= 57)) return 0.25;
    if (id == 40 || id == 47) return 0.20;
    if (id == 46 || id == 51 || id == 52) return 0.10;
    if (id == 49 || id == 58) return 0.06;
    if (id == 36 || id == 37) return 0.03;
    if (id == 50) return 0.02;
    return 0.0;
}

bool PlantUsesTiltedSheets(int id) {
    return (id >= 32 && id <= 38) || id == 40 || (id >= 42 && id <= 45) || id == 47 || (id >= 53 && id <= 57);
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

#endif // LIB_MATERIAL_OPAQUE_MATERIAL_GLSL
