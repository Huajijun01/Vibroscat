#ifndef LIB_MATERIAL_SURFACE_PACKING_GLSL
#define LIB_MATERIAL_SURFACE_PACKING_GLSL

#include "/lib/contract/settings.glsl"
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

const int TRANSLUCENT_NORMAL_CODE_CENTER = 128;
const float TRANSLUCENT_NORMAL_CODE_SCALE = 127.0;
const int TRANSLUCENT_ID_NONE = 0;
const int TRANSLUCENT_ID_WATER = 16;
const int TRANSLUCENT_ID_ICE = 17;
const int TRANSLUCENT_ID_CLEAR_GLASS = 18;
const int TRANSLUCENT_ID_TINTED_GLASS = 19;
const int TRANSLUCENT_ID_STAINED_GLASS = 20;
const int TRANSLUCENT_ID_MAX = 255;

#if defined(DISTANT_SURFACE_ACTIVE)
// colortex1.a reserves zero for an absent layer.
const int TRANSLUCENT_ID_DISTANT_GENERIC = TRANSLUCENT_ID_MAX;

// colortex11 stores FP16 color bits in UNORM16 channels and linear opacity in A.
vec4 PackDistantLayerColor(vec3 premultiplied_color, float opacity) {
    uint rg = packHalf2x16(premultiplied_color.rg);
    uint b = packHalf2x16(vec2(premultiplied_color.b, 0.0));
    return vec4(vec3(rg & 65535u, rg >> 16, b) * (1.0 / 65535.0), opacity);
}
#endif // defined(DISTANT_SURFACE_ACTIVE)

#if defined(DISTANT_SCENE_ACTIVE)
vec4 UnpackDistantLayerColor(vec4 layer) {
    uvec3 bits = uvec3(round(layer.rgb * 65535.0));
    return vec4(unpackHalf2x16(bits.r | (bits.g << 16)), unpackHalf2x16(bits.b).x, layer.a);
}
#endif // defined(DISTANT_SCENE_ACTIVE)

bool IsThinGlass(int translucent_id) {
    return translucent_id == TRANSLUCENT_ID_CLEAR_GLASS
        || translucent_id == TRANSLUCENT_ID_TINTED_GLASS
        || translucent_id == TRANSLUCENT_ID_STAINED_GLASS;
}

// Dithered 8-bit sky lightmap byte shared by all translucent surfaces; sampling
// strictly within the quantization step preserves exact skylight codes.
float PackTranslucentSkylight(float lm_sky, float skylight_noise) {
    float skylight_threshold = (skylight_noise * 255.0 + 0.5) * (1.0 / 256.0);
    return floor(saturate(lm_sky) * 255.0 + skylight_threshold) * (1.0 / 255.0);
}

// colortex2: signed-square-root 8-bit water tangent XY in RG, dithered sky
// lightmap in B for every translucent surface, and the raw block.properties
// translucent material ID in A (0 = none, 16 = water, 17 = ice, 18-20 = glass).
vec4 PackTranslucentWaterSurface(vec2 normal_xy, float lm_sky, float skylight_noise, int translucent_id) {
    vec2 signed_root = sign(normal_xy) * sqrt(abs(normal_xy));
    ivec2 normal_code = ivec2(floor(signed_root * TRANSLUCENT_NORMAL_CODE_SCALE + 0.5))
        + TRANSLUCENT_NORMAL_CODE_CENTER;
    return vec4(vec2(normal_code) * (1.0 / 255.0), PackTranslucentSkylight(lm_sky, skylight_noise),
        float(translucent_id) * (1.0 / 255.0));
}

// Non-water translucents leave RG zero and store the sky lightmap and raw ID bytes.
vec4 PackTranslucentSurfaceData(int translucent_id, float lm_sky, float skylight_noise) {
    return vec4(0.0, 0.0, PackTranslucentSkylight(lm_sky, skylight_noise),
        float(translucent_id) * (1.0 / 255.0));
}

vec2 UnpackTranslucentNormalXY(uvec2 packed_bytes) {
    ivec2 code = ivec2(packed_bytes);
    vec2 signed_root = vec2(code - TRANSLUCENT_NORMAL_CODE_CENTER) * (1.0 / TRANSLUCENT_NORMAL_CODE_SCALE);
    return signed_root * abs(signed_root);
}

int UnpackTranslucentId(vec4 surface) {
    return int(surface.a * 255.0 + 0.5);
}

#endif // LIB_MATERIAL_SURFACE_PACKING_GLSL
