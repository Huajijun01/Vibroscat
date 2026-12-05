#ifndef LIB_MATERIAL_MATERIAL_DEFAULTS_GLSL
#define LIB_MATERIAL_MATERIAL_DEFAULTS_GLSL

// Legacy scalar-metalness path; opaque geometry uses the PBR resolve in lib/material/surface_material.glsl.
// Returns vec2(roughness, metalness); the spec texel's emission/reserved channels are unused.
vec2 MaterialDefaults(vec4 spec) {
    return vec2(1.0 - spec.r, spec.g);
}

#endif // LIB_MATERIAL_MATERIAL_DEFAULTS_GLSL
