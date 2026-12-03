#ifndef LIB_LIGHTING_GI_RSM_PAYLOAD_GLSL
#define LIB_LIGHTING_GI_RSM_PAYLOAD_GLSL

#include "/lib/core/math_scalar.glsl"
#include "/lib/core/packing.glsl"
#include "/lib/color/color_conversion.glsl"

// RGBA8, nearest-only: Rec.2020 diffuse reflectance in RGB565 (sRGB-curve
// companding) + oct8 normal bytes; companding preserves dark colors without
// widening shadowcolor0. Encode and decode take or produce linear scene reflectance.
vec4 EncodeRSMSource(vec3 diffuse_reflectance, vec3 normal_shadow) {
    uvec3 rgb = uvec3(round(saturate(FromLinear(diffuse_reflectance)) * vec3(31.0, 63.0, 31.0)));
    uint packed_rgb = (rgb.r << 11u) | (rgb.g << 5u) | rgb.b;
    vec2 encoded_normal = EncodeOctahedralNormal(normal_shadow);
    // All-zero RGBA8 is reserved for absent/translucent sources; black normals
    // can quantize to the octahedron's (0, 0) corner.
    if (all(lessThan(encoded_normal, vec2(0.5 / 255.0)))) encoded_normal.x = 1.0 / 255.0;
    return vec4(vec2(packed_rgb & 255u, packed_rgb >> 8u) / 255.0, encoded_normal);
}

vec3 DecodeRSMSource(vec4 source_data) {
    uvec2 bytes = uvec2(round(source_data.rg * 255.0));
    uint packed_rgb = bytes.x | (bytes.y << 8u);
    return ToLinear(vec3(packed_rgb >> 11u, (packed_rgb >> 5u) & 63u, packed_rgb & 31u) / vec3(31.0, 63.0, 31.0));
}

#endif // LIB_LIGHTING_GI_RSM_PAYLOAD_GLSL
