#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXBaseFittedLook(vec3 encoded) {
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

    vec3 graded = pow(max(encoded * slope + offset, vec3(0.0)), power);
    float luma = Rec709Luminance(graded);
    return luma + saturation * (graded - luma);
}
#endif // defined(AGX_LOOK_ACTIVE)

vec3 TonemapAgXBaseFitted(vec3 linear_rec709) {
    const vec3 inset_diagonal = vec3(0.80015594, 0.79998255, 0.79997176);
    const vec3 inset_weights = vec3(0.04235195, 0.078433603, 0.079194933);
    vec3 color = max(linear_rec709, 0.0);
    vec3 inset = color * inset_diagonal + dot(color, inset_weights);
    vec3 x = saturate((log2(max(inset, 2e-10)) + 12.47393) / 16.499999);

#if defined(AGX_LOOK_ACTIVE)
    // The 5/6 fit keeps the look in AgX Base encoding and maps middle gray to 0.5.
    vec3 t = x - 10.0 / 16.5;
    vec3 numerator = 13.658724275 * t + 2.3329049296;
    numerator = numerator * t + 7.9847190182;
    numerator = numerator * t + 0.3957496994;
    numerator = numerator * t + 0.825;

    vec3 denominator = 226.97639085 * t - 313.68442962;
    denominator = denominator * t + 198.33997505;
    denominator = denominator * t - 49.108873428;
    denominator = denominator * t + 17.939999077;
    denominator = denominator * t - 1.8763733871;
    denominator = denominator * t + 1.0;
    vec3 graded = saturate(AgXBaseFittedLook(x * numerator / denominator));

    // Approximate the inverse of the final pass's FromLinear after grading.
    vec3 scale = 0.10788952836 * graded - 0.03610562646;
    scale = scale * graded + 0.23397712856;
    scale = scale * graded + 0.65694461994;
    scale = scale * graded + 0.03729434961;
    return graded * scale;
#else
    // The 4/6 fit includes the inverse of FromLinear so the final pass reproduces the AgX Base sRGB curve.
    vec3 t = x - 0.75;
    vec3 numerator = 1.4076502323 * t + 4.9716920853;
    numerator = numerator * t + 5.5958099365;
    numerator = numerator * t + 2.7317419052;
    numerator = numerator * t + 0.55320650339;

    vec3 denominator = 577.68347168 * t - 269.64337158;
    denominator = denominator * t + 17.711734772;
    denominator = denominator * t + 6.1206474304;
    denominator = denominator * t + 10.174870491;
    denominator = denominator * t - 0.037605170161;
    denominator = denominator * t + 1.0;
    return saturate(numerator / denominator);
#endif // defined(AGX_LOOK_ACTIVE)
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
