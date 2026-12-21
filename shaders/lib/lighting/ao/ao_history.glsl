#ifndef LIB_LIGHTING_AO_AO_HISTORY_GLSL
#define LIB_LIGHTING_AO_AO_HISTORY_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/raytrace/ssr/ssr_depth.glsl"

// RG16 UNORM: R packs AO10/age6; G carries the squared-depth FP16 bit pattern
// normalized by the unified native plus selected distant source range. Age zero invalidates allocation
// clears and sky. Decode before filtering.
vec2 EncodeAOHistory(vec2 accumulated, float view_depth_m) {
    float ao_code = floor(saturate(accumulated.x) * 1023.0);
    float age_code = round(accumulated.y);
    uint depth_code = packHalf2x16(vec2(EncodeSquaredDepth(view_depth_m), 0.0)) & 65535u;
    return vec2(age_code * 1024.0 + ao_code, float(depth_code)) * (1.0 / 65535.0);
}

float DecodeAOHistory(float encoded) {
    return float(uint(round(encoded * 65535.0)) & 1023u) * (1.0 / 1023.0);
}

float AOHistoryAge(float encoded) {
    return floor(round(encoded * 65535.0) * (1.0 / 1024.0));
}

float AOHistoryViewDepth(float encoded) {
    float squared_depth = unpackHalf2x16(uint(round(encoded * 65535.0))).x;
    return sqrt(squared_depth) * u_squared_depth_decode;
}

#endif // LIB_LIGHTING_AO_AO_HISTORY_GLSL
