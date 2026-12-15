#ifndef LIB_WATER_WARP_GLSL
#define LIB_WATER_WARP_GLSL

#include "/lib/contract/uniforms.glsl"

// A 512 m repeat keeps the eight base cells 64 m wide. Displacement is at most 4 m.
vec2 WaterWarpOffset(vec2 absolute_xz) {
    float noise = textureLod(utex_water_worley_fbm, absolute_xz * (1.0 / 512.0), 0.0).r;
    return (noise - 0.5) * vec2(0.6, 0.8) * 8.0;
}

#endif // LIB_WATER_WARP_GLSL
