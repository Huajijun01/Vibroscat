#ifndef LIB_MATERIAL_VOXY_SURFACE_GLSL
#define LIB_MATERIAL_VOXY_SURFACE_GLSL

#include "/lib/contract/settings.glsl"

vec3 VoxyFaceNormal(uint face) {
    if (face == 0u) return vec3(0.0, -1.0, 0.0);
    if (face == 1u) return vec3(0.0, 1.0, 0.0);
    if (face == 2u) return vec3(0.0, 0.0, -1.0);
    if (face == 3u) return vec3(0.0, 0.0, 1.0);
    if (face == 4u) return vec3(-1.0, 0.0, 0.0);
    return vec3(1.0, 0.0, 0.0);
}

uvec2 VoxyLightLevels(vec2 light_map) {
    return uvec2(floor(light_map * 16.0));
}

int VoxyTerrainClass(uint custom_id) {
    if (custom_id == 24u) return DH_BLOCK_LAVA;
    // All other mapped block groups use the first ID in each four-ID family.
    if (custom_id % 4u != 1u) return DH_BLOCK_UNKNOWN;
#if !defined(PBR_TEXTURES_ACTIVE) || MATERIAL_FORMAT == 1
    if (custom_id >= 257u && custom_id <= 413u && custom_id != 281u) return DH_BLOCK_LEAVES;
#endif // !defined(PBR_TEXTURES_ACTIVE) || MATERIAL_FORMAT == 1
#if defined(BUILTIN_PBR_ACTIVE)
    if (custom_id == 513u) return DH_BLOCK_GRASS;
    if (custom_id == 517u) return DH_BLOCK_SAND;
    if (custom_id == 593u || custom_id == 625u) return DH_BLOCK_SNOW;
    if ((custom_id >= 605u && custom_id <= 613u) || (custom_id >= 629u && custom_id <= 649u)) return DH_BLOCK_DIRT;
    if (custom_id >= 673u && custom_id <= 705u) return DH_BLOCK_STONE;
    if (custom_id >= 709u && custom_id <= 725u) return DH_BLOCK_DEEPSLATE;
    if (custom_id == 749u) return DH_BLOCK_NETHER_STONE;
    if ((custom_id >= 777u && custom_id <= 789u) || (custom_id >= 849u && custom_id <= 865u)) return DH_BLOCK_METAL;
    if (custom_id >= 1025u && custom_id <= 1249u) return DH_BLOCK_WOOD;
    if (custom_id == 1261u) return DH_BLOCK_TERRACOTTA;
#endif // defined(BUILTIN_PBR_ACTIVE)
    if ((custom_id >= 1281u && custom_id <= 1285u)
            || (custom_id >= 1297u && custom_id <= 1305u)
            || (custom_id >= 1313u && custom_id <= 1341u)) return DH_BLOCK_ILLUMINATED;
    return DH_BLOCK_UNKNOWN;
}

#endif // LIB_MATERIAL_VOXY_SURFACE_GLSL
