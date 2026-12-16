#ifndef LIB_MATERIAL_OPAQUE_AUX_BYTE_GLSL
#define LIB_MATERIAL_OPAQUE_AUX_BYTE_GLSL

#include "/lib/contract/settings.glsl"
#if (defined(PBR_TEXTURES_ACTIVE) && MATERIAL_FORMAT == 1) || defined(GBUFFER_TERRAIN_ACTIVE)
#include "/lib/material/builtin_pbr/builtin_pbr_profiles.glsl"
#endif // (defined(PBR_TEXTURES_ACTIVE) && MATERIAL_FORMAT == 1) || defined(GBUFFER_TERRAIN_ACTIVE)

float ResolveOpaqueAuxByte(int material_class, vec4 spec_tex, bool has_specular_texture) {
#if defined(PBR_TEXTURES_ACTIVE)
#if MATERIAL_FORMAT == 1
    return BuiltinPlantPriorByte(material_class);
#else
    return has_specular_texture ? floor(spec_tex.b * 255.0 + 0.5) : 0.0;
#endif // MATERIAL_FORMAT == 1
#else
#if defined(GBUFFER_TERRAIN_ACTIVE)
    return BuiltinPlantPriorByte(material_class);
#else
    return 0.0;
#endif // defined(GBUFFER_TERRAIN_ACTIVE)
#endif // defined(PBR_TEXTURES_ACTIVE)
}

#endif // LIB_MATERIAL_OPAQUE_AUX_BYTE_GLSL
