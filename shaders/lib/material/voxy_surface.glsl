#ifndef LIB_MATERIAL_VOXY_SURFACE_GLSL
#define LIB_MATERIAL_VOXY_SURFACE_GLSL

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

#endif // LIB_MATERIAL_VOXY_SURFACE_GLSL
