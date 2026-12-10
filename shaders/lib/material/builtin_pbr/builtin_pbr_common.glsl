#ifndef LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_COMMON_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_COMMON_GLSL

#include "/lib/contract/settings.glsl"

const float BUILTIN_PBR_DEFAULT_ROUGHNESS = 0.90;

float BuiltinDielectricSelector(float f0_byte) {
#if MATERIAL_FORMAT == 0
    return (f0_byte + 0.5) / 255.0;
#else
    return 0.0;
#endif // MATERIAL_FORMAT == 0
}

#endif // LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_COMMON_GLSL
