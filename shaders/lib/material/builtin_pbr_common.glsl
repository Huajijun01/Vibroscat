#ifndef LIB_MATERIAL_BUILTIN_PBR_COMMON_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_COMMON_GLSL

#include "/lib/contract/settings.glsl"

const float BUILTIN_PBR_DEFAULT_ROUGHNESS = 0.90;

float BuiltinDielectricSelector(float f0_byte) {
#if MATERIAL_FORMAT == 0
    return (f0_byte + 0.5) / 255.0;
#else
    return 0.0;
#endif // MATERIAL_FORMAT == 0
}

// Unfiltered byte-color masks use the current atlas frame at native resolution.
vec3 BuiltinAtlasRGB(sampler2D atlas, vec2 atlas_uv) {
    ivec2 texel = ivec2(atlas_uv * vec2(textureSize(atlas, 0)));
    return texelFetch(atlas, texel, 0).rgb * 255.0;
}

// Ore speckle glow; the data value compiles away when the setting is disabled.
float BuiltinOreGlow(float emission) {
#ifdef ORE_SPECKLE_EMISSION
    return emission;
#else
    return 0.0;
#endif // ORE_SPECKLE_EMISSION
}

#endif // LIB_MATERIAL_BUILTIN_PBR_COMMON_GLSL
