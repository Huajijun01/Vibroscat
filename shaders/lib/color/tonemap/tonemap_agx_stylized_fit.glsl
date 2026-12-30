#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_STYLIZED_FIT_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_STYLIZED_FIT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

// Stylized AgX Fit (mode 13), fitted from the original AgX (Troy James Sobotka, https://github.com/sobotka/AgX).
// Golden and Punchy look parameter values follow Benjamin Wrensch's Minimal AgX
// Implementation (MIT; licenses/THIRD_PARTY_NOTICES.md section 9).

const float AGX_STYLIZED_COMPRESSION = 0.05;
const float AGX_STYLIZED_MIN_LOG2 = -12.473931188332412333;
const float AGX_STYLIZED_DYNAMIC_RANGE = 16.5; // EV from AGX_STYLIZED_MIN_LOG2 to white.
const vec3 AGX_STYLIZED_NEUTRAL_WEIGHTS = vec3(0.2120053547549465, 0.3921825078090138, 0.3958121374360396);

vec3 AgXStylizedInset(vec3 color) {
    float neutral = dot(color, AGX_STYLIZED_NEUTRAL_WEIGHTS);
    return mix(color, vec3(neutral), AGX_STYLIZED_COMPRESSION);
}

vec3 AgXStylizedOutset(vec3 color) {
    float neutral = dot(color, AGX_STYLIZED_NEUTRAL_WEIGHTS);
    return (color - AGX_STYLIZED_COMPRESSION * vec3(neutral)) / (1.0 - AGX_STYLIZED_COMPRESSION);
}

float AgXStylizedCurve(float value) {
    float d = 1.0 + value * (1.708118732458 * value - 2.376336979234);
    float n = value * (0.1600224269525 + value * (0.509368484632 * value - 0.3376091583725));
    return n / d;
}

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXStylizedLook(vec3 val) {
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

vec3 TonemapAgXStylizedFit(vec3 linear_rgb) {
    vec3 working = AgXStylizedInset(max(linear_rgb, 0.0));
    working = (log2(max(working, 2e-10)) - AGX_STYLIZED_MIN_LOG2) / AGX_STYLIZED_DYNAMIC_RANGE;
    working = saturate(working);

    working = vec3(
        AgXStylizedCurve(working.x),
        AgXStylizedCurve(working.y),
        AgXStylizedCurve(working.z));

#if defined(AGX_LOOK_ACTIVE)
    working = AgXStylizedLook(working);
#endif // defined(AGX_LOOK_ACTIVE)

    working = AgXStylizedOutset(working);
    return ToLinear(saturate(working));
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_STYLIZED_FIT_GLSL
