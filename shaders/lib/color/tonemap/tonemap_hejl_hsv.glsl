// Filmic curve fit, Jim Hejl (2015):
// https://twitter.com/jimhejl/status/633777619998130176

#ifndef LIB_COLOR_TONEMAP_TONEMAP_HEJL_HSV_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_HEJL_HSV_GLSL

#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

const float HEJL_HSV_WHITE_POINT = 11.2;

// Hue repair in a pure-2.2 domain; retention fades correction toward white
// to preserve Oklab highlight lightness.
vec3 TonemapHejlHSV(vec3 linear_rgb) {
    vec4 working = vec4(linear_rgb, HEJL_HSV_WHITE_POINT);
    vec4 curve = 1.425 * working + 0.05;
    vec4 mapped_buffer = (working * curve + 0.004) / (working * (curve + 0.55) + 0.0491) - 0.0821;
    vec3 mapped = saturate(mapped_buffer.rgb / mapped_buffer.w);

    vec3 original_hsv = RGBToHSV(pow(linear_rgb, vec3(1.0 / 2.2)));
    vec3 mapped_hsv = RGBToHSV(pow(mapped, vec3(1.0 / 2.2)));
    if (original_hsv.y > 1.0e-7 && mapped_hsv.y > 1.0e-7) {
        float luma = Rec709Luminance(mapped);
        float luma_squared = luma * luma;
        float retention = 1.0 - luma_squared * luma_squared;
        retention *= retention;
        retention *= retention;
        float hue_offset = original_hsv.x - mapped_hsv.x;
        hue_offset -= floor(hue_offset + 0.5);
        mapped_hsv.x = fract(mapped_hsv.x + retention * hue_offset);
    }

    vec3 repaired = HSVToRGB(vec3(mapped_hsv.x, saturate(mapped_hsv.y), mapped_hsv.z));
    return pow(saturate(repaired), vec3(2.2));
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_HEJL_HSV_GLSL
