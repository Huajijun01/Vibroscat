#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_GT_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_GT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

const float AGX_GT_GAMUT_COMPRESSION = 0.05;
const vec3 AGX_GT_NEUTRAL_WEIGHTS = vec3(0.2120053547549465, 0.3921825078090138, 0.3958121374360396);

const float AGX_GT_WHITE_HUE_RETENTION = 0.5;
const float AGX_GT_BLACK_HUE_RETENTION = 1.0;

float AgXGTCurveComponent(float value) {
    const float slope = 0.78;
    const float knee = 0.40;
    const float headroom = 1.0 - slope * knee;
    if (value <= knee) {
        return slope * value;
    }

    // Normalize the shoulder to match the slope at the knee and approach display white.
    float t = (value - knee) * (slope / headroom);
    return 1.0 - headroom / (1.0 + t * (1.0 + 0.62 * t));
}

// Hue repair in a pure-2.2 domain: original_linear is scene color, mapped the tone-scaled display value.
vec3 AgXGTRepairHue(vec3 original_linear, vec3 mapped) {
    vec3 original_hsv = RGBToHSV(pow(max(original_linear, 0.0), vec3(1.0 / 2.2)));
    vec3 mapped_hsv = RGBToHSV(mapped);
    float normalized_value = saturate(mapped_hsv.z);

    if (original_hsv.y > 1.0e-7 && mapped_hsv.y > 1.0e-7) {
        float retention = mix(AGX_GT_BLACK_HUE_RETENTION, AGX_GT_WHITE_HUE_RETENTION, normalized_value);
        float hue_offset = original_hsv.x - mapped_hsv.x;
        hue_offset -= floor(hue_offset + 0.5);
        mapped_hsv.x = fract(mapped_hsv.x + retention * hue_offset);
    }

    return HSVToRGB(vec3(mapped_hsv.x, saturate(mapped_hsv.y), mapped_hsv.z));
}

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXGTLook(vec3 val) {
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

vec3 TonemapAGXGT(vec3 linear_rgb) {
    vec3 original = max(linear_rgb, 0.0);
    vec3 working = original * 1.35;
    float neutral = dot(working, AGX_GT_NEUTRAL_WEIGHTS);
    working = mix(working, vec3(neutral), AGX_GT_GAMUT_COMPRESSION);
    working = vec3(AgXGTCurveComponent(working.x), AgXGTCurveComponent(working.y), AgXGTCurveComponent(working.z));

    working = pow(working, vec3(1.0 / 2.2));
#if defined(AGX_LOOK_ACTIVE)
    working = AgXGTLook(working);
#endif // defined(AGX_LOOK_ACTIVE)

    neutral = dot(working, AGX_GT_NEUTRAL_WEIGHTS);
    working = (working - AGX_GT_GAMUT_COMPRESSION * vec3(neutral)) / (1.0 - AGX_GT_GAMUT_COMPRESSION);

    working = AgXGTRepairHue(original, working);

    return pow(saturate(working), vec3(2.2));
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_GT_GLSL
