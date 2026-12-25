#ifndef LIB_MATERIAL_DH_MATERIAL_GLSL
#define LIB_MATERIAL_DH_MATERIAL_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/packing.glsl"
#if defined(BUILTIN_PBR_ACTIVE)
#include "/lib/material/builtin_pbr/builtin_pbr_common.glsl"
#include "/lib/material/builtin_pbr/builtin_pbr_finishes.glsl"
#endif // defined(BUILTIN_PBR_ACTIVE)
#include "/lib/material/surface_material.glsl"
#include "/lib/material/surface_packing.glsl"

// RGB stores roughness, specular selector and emission. A is the unscaled aux byte.
vec4 DistantTerrainMaterial(int material_id, vec3 albedo_srgb) {
    vec4 material = vec4(0.85, DefaultSpecularSelector(), 0.0, 0.0);
    if (material_id == DH_BLOCK_LAVA || material_id == DH_BLOCK_ILLUMINATED) {
        material.b = 1.0;
    }
#if defined(BUILTIN_PBR_ACTIVE)
    // Use the base finishes of the corresponding terrain classes. LOD colors cannot identify ore speckles.
    if (material_id == DH_BLOCK_LEAVES) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 220.0);
        material.g = BUILTIN_DIELECTRIC_SELECTOR(9.0);
        material.a = 170.0;
    } else if (material_id == DH_BLOCK_GRASS) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 124.0, 180.0);
    } else if (material_id == DH_BLOCK_DIRT) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0);
    } else if (material_id == DH_BLOCK_SAND) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.94, 0.88, 115.0, 226.0);
    } else if (material_id == DH_BLOCK_STONE) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.90, 0.70, 104.0, 143.0);
    } else if (material_id == DH_BLOCK_DEEPSLATE) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.71, 0.63, 48.0, 121.0);
    } else if (material_id == DH_BLOCK_NETHER_STONE) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.76, 0.68, 31.0, 80.0);
    } else if (material_id == DH_BLOCK_WOOD) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 82.3, 160.6);
        material.g = BUILTIN_DIELECTRIC_SELECTOR(11.0);
    } else if (material_id == DH_BLOCK_METAL) {
        material.r = BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 74.0, 230.0);
#if defined(BUILTIN_PBR_METALS)
        material.g = 1.0;
#endif // defined(BUILTIN_PBR_METALS)
    } else if (material_id == DH_BLOCK_SNOW) {
        material = BUILTIN_FINISH_037;
    } else if (material_id == DH_BLOCK_TERRACOTTA) {
        material = BUILTIN_FINISH_024;
    }
#elif !defined(PBR_TEXTURES_ACTIVE) || MATERIAL_FORMAT == 1
    if (material_id == DH_BLOCK_LEAVES) material.a = 122.0;
#endif // defined(BUILTIN_PBR_ACTIVE)
    return material;
}

void PackDistantTerrain(
        vec3 albedo_srgb,
        vec4 material,
        vec3 normal_world,
        vec2 lmcoord,
        out vec4 albedo_material,
        out vec4 geometry,
        out vec4 surface) {
    vec2 normal_oct = EncodeOctahedralNormal(normal_world);
    albedo_material = vec4(albedo_srgb, material.a / 255.0);
    geometry = vec4(normal_oct, lmcoord);
    surface = PackOpaqueSurface(normal_oct, vec4(material.rgb, 1.0));
}

#endif // LIB_MATERIAL_DH_MATERIAL_GLSL
