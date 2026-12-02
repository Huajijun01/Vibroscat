#ifndef LIB_WATER_SURFACE_WARP_GLSL
#define LIB_WATER_SURFACE_WARP_GLSL

#include "/lib/contract/uniforms.glsl"

// Absolute world XZ in metres -> metres; one 1024 m cloud-atlas repeat bounds the
// displacement at 4 m.
vec2 WaterSurfaceWarpOffset(vec2 absolute_xz) {
    float noise = textureLod(utex_cloud_distribution_tex, absolute_xz * (1.0 / 1024.0), 0.0).r;
    return (noise - 0.5) * vec2(0.6, 0.8) * 8.0;
}

#endif // LIB_WATER_SURFACE_WARP_GLSL
