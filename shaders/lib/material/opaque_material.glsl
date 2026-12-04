#ifndef LIB_MATERIAL_OPAQUE_MATERIAL_GLSL
#define LIB_MATERIAL_OPAQUE_MATERIAL_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Specular channels follow MATERIAL_FORMAT (contract/settings.glsl): both store smoothness
// in R and the F0/metalness byte in G. LabPBR: R perceptual (roughness = 1 - R), B aux
// (porosity/SSS), A emission (255 = none). oldPBR: R smoothness, G continuous metalness,
// B emission, A reserved.
// Material classes (assigned in block.properties) are gbuffer-local: 0 no property,
// 1 end portal, 16-23 translucent, 32-63 plants (one fused built-in SSS-prior/wind enum),
// >= 256 built-in PBR. The deferred colortex1.a slot carries the LabPBR aux byte: _s.b
// in LabPBR resource-pack mode, or PlantSSSPriorByte() in Built-in PBR, No PBR and the oldPBR fallback.

const int MATERIAL_END_PORTAL = 1;

float LabPBREmission(float encoded) {
    float value = floor(encoded * 255.0 + 0.5);
    return value >= 255.0 ? 0.0 : value / 254.0;
}

// Returns vec3(perceptual_roughness, specular_selector, emission); the channel
// order matches the packed surface material of the deferred gbuffer. B is decoded
// separately as the aux byte (DecodeSSSAmount).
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

// Empirical plant tissue amounts for the Built-in PBR and oldPBR SSS byte.
// Classes are 32-63 in block.properties; consumers call PlantSSSPriorByte.
// Binary decision tree: the range test rejects every non-plant class, then the
// canopy leaf and grass family take the shortest paths ahead of the rest.
float PlantTransmissionPrior(int id) {
    if (id < 32 || id > 63) return 0.0;

    if (id == 41) return 0.30;                          // canopy leaf
    if (id < 36) return 0.35;                           // grass tuft, seagrass, tall grass

    if (id < 42) {                                      // 36-40
        if (id < 38) return 0.03;                       // dead bush, dry grass
        if (id < 40) return id == 38 ? 0.30 : 0.25;     // crop, flower
        return 0.20;                                    // sapling shrub
    }

    if (id < 52) {                                      // 42-51
        if (id < 45) return 0.30;                       // vine family
        if (id < 48) return id == 45 ? 0.25 : (id == 46 ? 0.10 : 0.20);
        if (id < 50) return id == 49 ? 0.06 : 0.0;      // stalk, moss
        return id == 50 ? 0.02 : 0.10;                  // strand, sea pickle
    }

    if (id < 55) return id < 53 ? 0.10 : 0.30;          // coral fan, pitcher crop
    if (id < 58) return 0.25;                           // tall bloom, open eyeblossom
    return id == 58 ? 0.06 : 0.0;                       // glow lichen, unused classes
}

// LabPBR B byte for the built-in plant prior: 65 = 0%, 255 = 100%.
float PlantSSSPriorByte(int id) {
    float amount = PlantTransmissionPrior(id);
    return amount <= 0.0 ? 0.0 : 65.0 + floor(amount * 190.0 + 0.5);
}

// LabPBR B -> SSS amount: 0..64 is porosity, 65..255 is SSS.
float DecodeSSSAmount(float aux) {
    float value = floor(aux * 255.0 + 0.5);
    return value < 65.0 ? 0.0 : (value - 65.0) / 190.0;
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
