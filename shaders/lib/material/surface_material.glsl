#ifndef LIB_MATERIAL_SURFACE_MATERIAL_GLSL
#define LIB_MATERIAL_SURFACE_MATERIAL_GLSL

#include "/lib/contract/settings.glsl"

struct SurfaceMaterial {
    // Scene-linear base color in the pack's working color space.
    vec3 albedo;
    // Scene-linear reflectance at normal incidence.
    vec3 f0;
    // Perceptual roughness; the GGX alpha is its square with a 0.002 floor, taken through GgxAlpha.
    float roughness;
    // 0 or 1 under LabPBR, the G value under oldPBR; scales every diffuse term.
    float metalness;
};

// LabPBR v1.3 predefined metals, G bytes 230-237: normal-incidence F0 from the standard's (n, k) table.
const vec3 LABPBR_IRON_F0 = vec3(0.5312288, 0.5123572, 0.4958285);
const vec3 LABPBR_GOLD_F0 = vec3(0.9442300, 0.7761021, 0.3734020);
const vec3 LABPBR_ALUMINUM_F0 = vec3(0.9122980, 0.9138506, 0.9196806);
const vec3 LABPBR_CHROME_F0 = vec3(0.5555968, 0.5545371, 0.5547794);
const vec3 LABPBR_COPPER_F0 = vec3(0.9259522, 0.7209016, 0.5041542);
const vec3 LABPBR_LEAD_F0 = vec3(0.6324838, 0.6259371, 0.6414789);
const vec3 LABPBR_PLATINUM_F0 = vec3(0.6788492, 0.6424006, 0.5884096);
const vec3 LABPBR_SILVER_F0 = vec3(0.9620000, 0.9494681, 0.9221157);

// selector_byte is one of the predefined-metal bytes, 230-237.
// An if binary search: this lookup must not index an array with a per-pixel value.
vec3 LabpbrPredefinedMetalF0(float selector_byte) {
    if (selector_byte < 234.0) {
        if (selector_byte < 232.0) {
            if (selector_byte < 231.0) return LABPBR_IRON_F0;
            return LABPBR_GOLD_F0;
        }
        if (selector_byte < 233.0) return LABPBR_ALUMINUM_F0;
        return LABPBR_CHROME_F0;
    }
    if (selector_byte < 236.0) {
        if (selector_byte < 235.0) return LABPBR_COPPER_F0;
        return LABPBR_LEAD_F0;
    }
    if (selector_byte < 237.0) return LABPBR_PLATINUM_F0;
    return LABPBR_SILVER_F0;
}

// selector is the specular texel's G channel; MATERIAL_FORMAT sets its encoding.
SurfaceMaterial ResolveSurfaceMaterial(vec3 albedo, float roughness, float selector) {
    float selector_byte = floor(selector * 255.0 + 0.5);
    SurfaceMaterial material;
    material.albedo = albedo;
    material.roughness = roughness;
#if MATERIAL_FORMAT == 0
    if (selector_byte < 230.0) {
        material.metalness = 0.0;
        material.f0 = vec3(selector_byte / 255.0);
    } else if (selector_byte <= 237.0) {
        material.metalness = 1.0;
        material.f0 = LabpbrPredefinedMetalF0(selector_byte) * albedo;
    } else {
        material.metalness = 1.0;
        material.f0 = albedo;
    }
#else
    material.f0 = mix(vec3(0.04), albedo, selector);
    material.metalness = selector;
#endif // MATERIAL_FORMAT == 0
    return material;
}

#endif // LIB_MATERIAL_SURFACE_MATERIAL_GLSL
