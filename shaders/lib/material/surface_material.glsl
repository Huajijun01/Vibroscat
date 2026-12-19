#ifndef LIB_MATERIAL_SURFACE_MATERIAL_GLSL
#define LIB_MATERIAL_SURFACE_MATERIAL_GLSL

#include "/lib/contract/settings.glsl"

// LabPBR v1.3 predefined metals, G bytes 230-237: normal-incidence F0 from the standard's (n, k) table.
const vec3 LABPBR_IRON_F0 = vec3(0.5306640225, 0.5123605643, 0.4964038061);
const vec3 LABPBR_GOLD_F0 = vec3(0.9377919135, 0.7755483883, 0.3860194443);
const vec3 LABPBR_ALUMINUM_F0 = vec3(0.9123690775, 0.9138605374, 0.9195021622);
const vec3 LABPBR_CHROME_F0 = vec3(0.5555715303, 0.5545399633, 0.5547773772);
const vec3 LABPBR_COPPER_F0 = vec3(0.9196110077, 0.7208532597, 0.5114949169);
const vec3 LABPBR_LEAD_F0 = vec3(0.6324050168, 0.6259868815, 0.6410544767);
const vec3 LABPBR_PLATINUM_F0 = vec3(0.6776368873, 0.6423566743, 0.5901679685);
const vec3 LABPBR_SILVER_F0 = vec3(0.9615347864, 0.9494329147, 0.9229780441);

// selector_byte is one of the predefined-metal bytes, 230-237.
// An if binary search: this lookup must not index an array with a per-pixel value.
vec3 LabpbrPredefinedMetalF0(float selector_byte) {
    vec3 f0 = vec3(0.0);
    if (selector_byte < 234.0) {
        if (selector_byte < 232.0) {
            if (selector_byte < 231.0) {
                f0 = LABPBR_IRON_F0;
            } else {
                f0 = LABPBR_GOLD_F0;
            }
        } else if (selector_byte < 233.0) {
            f0 = LABPBR_ALUMINUM_F0;
        } else {
            f0 = LABPBR_CHROME_F0;
        }
    } else if (selector_byte < 236.0) {
        if (selector_byte < 235.0) {
            f0 = LABPBR_COPPER_F0;
        } else {
            f0 = LABPBR_LEAD_F0;
        }
    } else if (selector_byte < 237.0) {
        f0 = LABPBR_PLATINUM_F0;
    } else {
        f0 = LABPBR_SILVER_F0;
    }
    return f0;
}

// selector is the specular texel's G channel; MATERIAL_FORMAT sets its encoding.
// f0 is scene-linear reflectance at normal incidence; metalness is 0 or 1 under LabPBR, the G value under oldPBR.
void ResolveSurfaceMaterial(vec3 albedo, float selector, out vec3 f0, out float metalness) {
    float selector_byte = floor(selector * 255.0 + 0.5);
#if MATERIAL_FORMAT == 0
    if (selector_byte < 230.0) {
        metalness = 0.0;
        f0 = vec3(selector_byte / 255.0);
    } else if (selector_byte <= 237.0) {
        metalness = 1.0;
        f0 = LabpbrPredefinedMetalF0(selector_byte) * albedo;
    } else {
        metalness = 1.0;
        f0 = albedo;
    }
#else
    f0 = mix(vec3(0.04), albedo, selector);
    metalness = selector;
#endif // MATERIAL_FORMAT == 0
}

// Neutral selector for absent specular data: LabPBR byte 10 is a 3.92% dielectric F0;
// oldPBR reaches the same 4% dielectric floor through its metalness selector.
float DefaultSpecularSelector() {
#if MATERIAL_FORMAT == 0
    return 10.0 / 255.0;
#else
    return 0.0;
#endif // MATERIAL_FORMAT == 0
}

#endif // LIB_MATERIAL_SURFACE_MATERIAL_GLSL
