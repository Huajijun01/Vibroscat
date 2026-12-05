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

// selector is the specular texel's G channel; MATERIAL_FORMAT sets its encoding.
SurfaceMaterial ResolveSurfaceMaterial(vec3 albedo, float roughness, float selector) {
    float selector_byte = floor(selector * 255.0 + 0.5);
    SurfaceMaterial material;
    material.albedo = albedo;
    material.roughness = roughness;
#if MATERIAL_FORMAT == 0
    bool metal = selector_byte >= 230.0;
    material.f0 = metal ? albedo : vec3(selector_byte / 255.0);
    material.metalness = metal ? 1.0 : 0.0;
#else
    material.f0 = mix(vec3(0.04), albedo, selector);
    material.metalness = selector;
#endif // MATERIAL_FORMAT == 0
    return material;
}

#endif // LIB_MATERIAL_SURFACE_MATERIAL_GLSL
