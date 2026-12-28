#ifndef LIB_COLOR_TONEMAP_TONEMAP_GT7_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_GT7_GLSL

#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

// GT7 tone mapping (mode 5), ported from the SIGGRAPH 2025 course sample
// gt7_tone_mapping.cpp (MIT; licenses/THIRD_PARTY_NOTICES.md section 2).

const mat3 GT7_CONES = mat3(
    vec3(1688.0, 683.0, 99.0),
    vec3(2146.0, 2951.0, 309.0),
    vec3(262.0, 462.0, 3688.0)) / 4096.0;
const mat3 GT7_PRIMARIES = mat3(
    vec3(3.43660669, -0.79132956, -0.02594990),
    vec3(-2.50645212, 1.98360045, -0.09891371),
    vec3(0.06984542, -0.19227090, 1.12486361));

// Input is linear Rec.2020 before the 2x gain.
vec3 TonemapGT7(vec3 linear_rgb) {
    vec3 rgb = max(2.0 * linear_rgb, 0.0);
    vec3 linear_weight = smoothstep(vec3(0.0), vec3(0.538), rgb);
    vec3 toe = mix(0.538 * pow(rgb / 0.538, vec3(1.28)), rgb, linear_weight);
    // SDR shoulder with alpha 0.25 and 250-nit paper white.
    vec3 shoulder = 2.96333333 - 3.37335124 * exp2(-0.778432576 * rgb);
    vec3 mapped = mix(toe, shoulder, greaterThanEqual(rgb, vec3(1.11)));

    const float offset = 0.001953125;
    vec3 cones = log2(GT7_CONES * rgb + offset);
    float intensity = 0.5 * (cones.x + cones.y);
    vec2 lm = (GT7_CONES * mapped).xy + offset;
    float target = 0.5 * log2(lm.x * lm.y);

    // Correct the change in log slope as the shoulder compresses highlights.
    float fade = 1.0 - smoothstep(1.154, 2.621, intensity);
    float chroma = fade * (1.0 + 0.026 * (intensity - target));
    vec3 restored = GT7_PRIMARIES * (exp2(target + chroma * (cones - intensity)) - offset);
    // The 40/60 blend includes the 100/250 SDR scale.
    vec3 sdr = min(0.16 * mapped + 0.24 * max(restored, 0.0), 1.0);
    return saturate(LINEAR_REC2020_TO_REC709 * sdr);
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_GT7_GLSL
