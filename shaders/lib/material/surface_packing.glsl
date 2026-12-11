#ifndef LIB_MATERIAL_SURFACE_PACKING_GLSL
#define LIB_MATERIAL_SURFACE_PACKING_GLSL

#include "/lib/core/math_scalar.glsl"

// RGBA16 UNORM: oct8 shading normal in RG, rough8/selector8 in B,
// emission8/AO8 in A. colortex1.a carries the LabPBR aux byte (B:
// porosity/SSS), the built-in material SSS byte, the plant fallback, or the
// unified particle prior.
vec4 PackOpaqueSurface(vec2 normal_oct, vec4 material_data) {
    vec4 codes = floor(saturate(material_data) * 255.0);
    vec2 normal_codes = floor(normal_oct * 255.0 + 0.5);
    return vec4(normal_codes * (1.0 / 255.0), (codes.r + 256.0 * codes.g) * (1.0 / 65535.0), (codes.b + 256.0 * codes.a) * (1.0 / 65535.0));
}

vec2 UnpackOpaqueReflectance(vec4 surface) {
    uint code = uint(round(surface.b * 65535.0));
    return vec2(code & 255u, code >> 8) * (1.0 / 255.0);
}

vec4 UnpackOpaqueMaterial(vec4 surface) {
    uvec2 codes = uvec2(round(surface.ba * 65535.0));
    return unpackUnorm4x8(codes.x | (codes.y << 16));
}

const int TRANSLUCENT_NORMAL_CODE_CENTER = 2048;
const float TRANSLUCENT_NORMAL_CODE_SCALE = 2047.0;

// colortex2: signed-square-root 12-bit tangent XY in RG (high bytes) and A
// (X high nibble, Y low nibble). B holds dithered skylight. Zero RGA marks non-water.
vec4 PackTranslucentWaterSurface(vec2 normal_xy, float lm_sky, float skylight_noise) {
    vec2 magnitude = sqrt(abs(normal_xy));
    ivec2 centered = ivec2(sign(normal_xy) * floor(magnitude * TRANSLUCENT_NORMAL_CODE_SCALE + 0.5));
    uvec2 code = uvec2(centered + TRANSLUCENT_NORMAL_CODE_CENTER);
    uvec2 high = code >> 4u;
    uvec2 low = code & 15u;
    uint alpha_byte = (low.x << 4u) | low.y;
    // Sample strictly within the quantization step to preserve exact skylight codes.
    float skylight_threshold = (skylight_noise * 255.0 + 0.5) * (1.0 / 256.0);
    float skylight_byte = floor(saturate(lm_sky) * 255.0 + skylight_threshold);
    return vec4(vec2(high), skylight_byte, float(alpha_byte)) * (1.0 / 255.0);
}

vec2 UnpackTranslucentNormalXY(uvec3 packed_bytes) {
    uvec2 low = uvec2(packed_bytes.z >> 4u, packed_bytes.z & 15u);
    ivec2 code = ivec2((packed_bytes.xy << 4u) | low);
    vec2 signed_root = vec2(code - TRANSLUCENT_NORMAL_CODE_CENTER) * (1.0 / TRANSLUCENT_NORMAL_CODE_SCALE);
    return signed_root * abs(signed_root);
}

#endif // LIB_MATERIAL_SURFACE_PACKING_GLSL
