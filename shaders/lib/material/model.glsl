#ifndef LIB_MATERIAL_MODEL_GLSL
#define LIB_MATERIAL_MODEL_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Specular channels follow MATERIAL_FORMAT (contract/settings.glsl): both store smoothness
// in R and the F0/metalness byte in G. LabPBR: R perceptual (roughness = 1 - R), B auxiliary,
// A emission (255 = none). oldPBR: R smoothness, G continuous metalness, B emission, A reserved.
// materialID (assigned in block.properties): 0 no property, 1 end portal, 16-23
// translucent, 32-63 plants (one fused SSS/wind enum), 64 opaque hand via entityId,
// >= 256 built-in PBR only (rewritten to 0 before the deferred ID write).

const int MATERIAL_END_PORTAL = 1;

struct OpaqueMaterial {
    float perceptual_roughness;
    float specular_selector;
    float emission;
    float auxiliary;
};

struct PBRMaterial {
    float perceptual_roughness;
    float alpha;
    vec3 f0;
    float diffuse_weight;
    float emission;
    float auxiliary;
};

float LabPBREmission(float encoded) {
    float value = floor(encoded * 255.0 + 0.5);
    return value >= 255.0 ? 0.0 : value / 254.0;
}

OpaqueMaterial DecodeOpaqueMaterial(vec4 spec) {
    OpaqueMaterial m;
    m.perceptual_roughness = 1.0 - spec.r;
    m.specular_selector = spec.g;
#if MATERIAL_FORMAT == 0
    m.emission = LabPBREmission(spec.a);
    m.auxiliary = spec.b;
#else
    m.emission = spec.b;
    m.auxiliary = spec.a;
#endif
    return m;
}

PBRMaterial ResolveOpaquePBR(vec3 albedo, float roughness, float selector,
        float emission, float auxiliary) {
    PBRMaterial m;
    float selector_byte = floor(selector * 255.0 + 0.5);
    m.perceptual_roughness = roughness;
    m.alpha = max(roughness * roughness, 0.002);
#if MATERIAL_FORMAT == 0
    bool metal = selector_byte >= 230.0;
    m.f0 = metal ? albedo : vec3(selector_byte / 255.0);
    m.diffuse_weight = metal ? 0.0 : 1.0;
#else
    m.f0 = mix(vec3(0.04), albedo, selector);
    m.diffuse_weight = 1.0 - selector;
#endif
    m.emission = emission;
    m.auxiliary = auxiliary;
    return m;
}

// Empirical SSS class amounts; LOW uses them as thin-layer transmission priors.
// Classes are the plant enum 32-63 in block.properties.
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

// Geometric cutout averaging footprint, independent of optical transport.
float PlantShadowFootprint(int id) {
    if (id == 41) return 0.040;
    if (id == 32 || id == 33 || id == 34 || id == 35 || id == 38 || id == 40
        || (id >= 42 && id <= 45) || id == 47 || (id >= 53 && id <= 57)) return 0.020;
    if (id == 36 || id == 37 || id == 46 || (id >= 49 && id <= 52) || id == 58) return 0.010;
    return 0.0;
}

bool PlantUsesTiltedSheets(int id) {
    return (id >= 32 && id <= 38) || id == 40 || (id >= 42 && id <= 45) || id == 47
        || (id >= 53 && id <= 57);
}

// LabPBR normals: XY remapped [0,1] -> [-1,1], Z reconstructed positive. oldPBR: full RGB,
// which bilinear filtering can shorten below unit length, hence the renormalize.
vec3 DecodeMaterialNormal(vec3 packed_normal) {
#if MATERIAL_FORMAT == 0
    vec2 xy = packed_normal.xy * 2.0 - 1.0;
    return vec3(xy, sqrt(saturate(1.0 - dot(xy, xy))));
#else
    return normalize(packed_normal * 2.0 - 1.0);
#endif
}

#endif // LIB_MATERIAL_MODEL_GLSL
