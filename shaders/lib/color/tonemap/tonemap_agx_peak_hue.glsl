#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_PEAK_HUE_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_PEAK_HUE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

// AgX-PeakHue (mode 13), modified from AgX (Troy James Sobotka, https://github.com/sobotka/AgX).
// AgX framework ported from DRT Bench agx_hsv.wgsl
// (GPL-3.0-only, modified; licenses/THIRD_PARTY_NOTICES.md section 1).
// Golden and Punchy look parameter values follow Benjamin Wrensch's Minimal AgX
// Implementation (MIT; licenses/THIRD_PARTY_NOTICES.md section 10).

// #define AGX_PEAK_HUE_RETENTION

const float AGX_PEAK_HUE_COMPRESSION = 0.05;
const float AGX_PEAK_HUE_MIN_LOG2 = -12.473931188332412333;
const float AGX_PEAK_HUE_INVERSE_DYNAMIC_RANGE = 0.060606060606060606;
const vec3 AGX_PEAK_HUE_NEUTRAL_WEIGHTS = vec3(0.2120053547549465, 0.3921825078090138, 0.3958121374360396);

// Oklab lightness proxy cbrt(dot(rgb, W)), fitted over the RGB chromaticity triangle
// with proxy error capped at 0.004.
const vec3 AGX_PEAK_HUE_LIGHTNESS_WEIGHTS = vec3(0.25238248, 0.65279015, 0.09482737);

// The rational Oklab hue approximation uses U = (5L + 6M + S)/12 and V = (L + 6M + 5S)/12
// from linear LMS. Differences use the (R-G, B-G) basis to keep grays exact.
const vec2 AGX_PEAK_HUE_U_MINUS_PROXY = vec2(0.03268675376, 0.03280516372);
const vec2 AGX_PEAK_HUE_U_MINUS_V = vec2(0.10797300297, -0.19284423587);
const vec2 AGX_PEAK_HUE_M_MINUS_S = vec2(0.1236010363, -0.5225817439);
// Negative S column of the LMS-to-Rec.709 matrix projected onto the zero-proxy plane.
const vec3 AGX_PEAK_HUE_NEGATIVE_S_DIRECTION = vec3(-0.23355849416, 0.33873083088, -1.71020326637);
const float AGX_PEAK_HUE_EPSILON = 1.0e-30;

vec3 AgXPeakHueInset(vec3 color) {
    float neutral = dot(color, AGX_PEAK_HUE_NEUTRAL_WEIGHTS);
    return mix(color, vec3(neutral), AGX_PEAK_HUE_COMPRESSION);
}

vec3 AgXPeakHueOutset(vec3 color) {
    float neutral = dot(color, AGX_PEAK_HUE_NEUTRAL_WEIGHTS);
    return (color - AGX_PEAK_HUE_COMPRESSION * vec3(neutral)) / (1.0 - AGX_PEAK_HUE_COMPRESSION);
}

float AgXPeakHueCurveComponent(float value) {
    float d = 1.0 + value * (1.708118732458 * value - 2.376336979234);
    float n = value * (0.1600224269525 + value * (0.509368484632 * value - 0.3376091583725));
    return n / d;
}

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXPeakHueLook(vec3 val) {
    vec3 offset = vec3(0.0);
    vec3 slope = vec3(1.0);
    vec3 power = vec3(1.0);
    float saturation = 1.0;

#if AGX_LOOK_PRESET == 1
    slope = vec3(1.0, 0.9, 0.5);
    power = vec3(0.8);
    saturation = 0.8;
#elif AGX_LOOK_PRESET == 2
    power = vec3(1.35);
    saturation = 1.4;
#elif AGX_LOOK_PRESET == 3
    offset = vec3(AGX_LOOK_OFFSET_R, AGX_LOOK_OFFSET_G, AGX_LOOK_OFFSET_B);
    slope = vec3(AGX_LOOK_SLOPE_R, AGX_LOOK_SLOPE_G, AGX_LOOK_SLOPE_B);
    power = vec3(AGX_LOOK_CONTRAST);
    saturation = AGX_LOOK_SATURATION;
#endif // AGX_LOOK_PRESET == 1

    val = pow(max(val * slope + offset, vec3(0.0)), power);
    float luma = Rec709Luminance(val);
    return luma + saturation * (val - luma);
}
#endif // defined(AGX_LOOK_ACTIVE)

// With a common numerator of proxy * headroom, both faces of [0, peak] share one division.
float AgXPeakHueRadialBound(vec3 direction, float proxy, float headroom) {
    float upper = proxy * max(direction.r, max(direction.g, direction.b));
    float lower = -headroom * min(direction.r, min(direction.g, direction.b));
    return max(upper, lower);
}

// Keep the display-linear Rec.709 proxy fixed while matching the scene hue up to the mapped peak.
vec3 AgXPeakHueRepair(vec3 original_linear, vec3 mapped) {
    vec2 original_diff = original_linear.rb - original_linear.gg;
    vec2 mapped_diff = mapped.rb - mapped.gg;
    float original_offset = dot(original_diff, AGX_PEAK_HUE_LIGHTNESS_WEIGHTS.rb);
    float mapped_offset = dot(mapped_diff, AGX_PEAK_HUE_LIGHTNESS_WEIGHTS.rb);
    float original_proxy = original_linear.g + original_offset;
    float mapped_proxy = mapped.g + mapped_offset;
    float headroom = max(max(mapped_diff.x, mapped_diff.y), 0.0) - mapped_offset;

    vec3 original_direction = vec3(original_diff.x, 0.0, original_diff.y) - original_offset;
    float original_bound = AgXPeakHueRadialBound(original_direction, mapped_proxy, headroom);
    float u_minus_proxy = dot(original_diff, AGX_PEAK_HUE_U_MINUS_PROXY);
    float u_minus_v = dot(original_diff, AGX_PEAK_HUE_U_MINUS_V);
    float m_minus_s = dot(original_diff, AGX_PEAK_HUE_M_MINUS_S);
    float base_scale = (original_proxy + u_minus_proxy - u_minus_v) * (original_bound + headroom * u_minus_proxy);
    float correction = (original_bound - headroom * original_proxy) * u_minus_v * m_minus_s;
    vec3 direction = base_scale * original_direction + correction * AGX_PEAK_HUE_NEGATIVE_S_DIRECTION;

    float bound = AgXPeakHueRadialBound(direction, mapped_proxy, headroom);
    float scale = (mapped_proxy * headroom) / max(bound, AGX_PEAK_HUE_EPSILON);
    vec3 repaired = saturate(mapped_proxy + direction * scale);

#if defined(AGX_PEAK_HUE_RETENTION)
    float minimum = min(mapped.r, min(mapped.g, mapped.b));
    float fade = saturate(0.625 * (mapped_proxy + minimum * minimum) - 0.15625);
    repaired = mix(repaired, mapped, fade * fade);
#endif // defined(AGX_PEAK_HUE_RETENTION)

    return repaired;
}

vec3 TonemapAGXPeakHue(vec3 linear_rgb) {
    vec3 original = max(linear_rgb, 0.0);

    vec3 working = AgXPeakHueInset(original);
    working = (log2(max(working, 2e-10)) - AGX_PEAK_HUE_MIN_LOG2) * AGX_PEAK_HUE_INVERSE_DYNAMIC_RANGE;
    working = saturate(working);

    working = vec3(AgXPeakHueCurveComponent(working.x),
        AgXPeakHueCurveComponent(working.y),
        AgXPeakHueCurveComponent(working.z));

#if defined(AGX_LOOK_ACTIVE)
    working = AgXPeakHueLook(working);
#endif // defined(AGX_LOOK_ACTIVE)

    working = AgXPeakHueOutset(working);
    vec3 mapped = ToLinear(saturate(working));
    return AgXPeakHueRepair(original, mapped);
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_PEAK_HUE_GLSL
