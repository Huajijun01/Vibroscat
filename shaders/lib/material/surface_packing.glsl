#ifndef LIB_MATERIAL_SURFACE_PACKING_GLSL
#define LIB_MATERIAL_SURFACE_PACKING_GLSL

#include "/lib/core/math_scalar.glsl"

// RGBA16 UNORM: oct8 shading normal in RG, rough8/selector8 in B,
// emission8/AO8 in A. colortex1.a carries the LabPBR aux byte (B:
// porosity/SSS), the built-in material SSS byte, or the plant fallback.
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

// One colortex2 texel on its main side, written by the translucent gbuffers over
// deferred5's zero clear. Each perturbation component is an 11-bit fixed-point code
// over [-1, 1]: RG carry the high 8 bits, B the surface sky lightmap, and A the water
// flag in bit 7 with the codes' two 3-bit low halves in bits 5..3 (x) and 2..0 (y);
// non-water texels write A = 0, so composite1 tests the flag as a >= 0.5.
vec4 PackTranslucentSurface(vec2 perturb_view, float lm_sky, float water_flag) {
    vec2 fine = floor(saturate(perturb_view * 0.5 + 0.5) * 2047.0 + 0.5);
    vec2 high = floor(fine * (1.0 / 8.0));
    vec2 low = fine - high * 8.0;
    float a_byte = water_flag * (128.0 + low.x * 8.0 + low.y);
    return vec4(high * (1.0 / 255.0), lm_sky, a_byte * (1.0 / 255.0));
}

// Meaningful only for water texels (A >= 0.5); composite1 gates every read behind that flag.
vec2 UnpackTranslucentPerturb(vec4 surface) {
    float low_bits = floor(surface.a * 255.0 + 0.5) - 128.0;
    vec2 high = floor(surface.rg * 255.0 + 0.5);
    vec2 low = vec2(floor(low_bits * (1.0 / 8.0)), low_bits - floor(low_bits * (1.0 / 8.0)) * 8.0);
    return (high * 8.0 + low) * (2.0 / 2047.0) - 1.0;
}

#endif // LIB_MATERIAL_SURFACE_PACKING_GLSL
