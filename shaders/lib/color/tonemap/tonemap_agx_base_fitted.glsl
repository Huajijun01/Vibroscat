#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(AGX_LOOK_ACTIVE)
vec3 AgXBaseFittedLook(vec3 encoded) {
#if AGX_LOOK_PRESET == 1
    const vec3 offset = vec3(0.0);
    const vec3 slope = vec3(1.0, 0.9, 0.5);
    const vec3 power = vec3(0.8);
    const float saturation = 0.8;
#elif AGX_LOOK_PRESET == 2
    const vec3 offset = vec3(0.0);
    const vec3 slope = vec3(1.0);
    const vec3 power = vec3(1.35);
    const float saturation = 1.4;
#elif AGX_LOOK_PRESET == 3
    const vec3 offset = vec3(AGX_LOOK_OFFSET_R, AGX_LOOK_OFFSET_G, AGX_LOOK_OFFSET_B);
    const vec3 slope = vec3(AGX_LOOK_SLOPE_R, AGX_LOOK_SLOPE_G, AGX_LOOK_SLOPE_B);
    const vec3 power = vec3(AGX_LOOK_CONTRAST);
    const float saturation = AGX_LOOK_SATURATION;
#endif // AGX_LOOK_PRESET == 1

    // Only a negative offset can take the nonnegative curve output below zero.
    vec3 graded = encoded * slope + offset;
    if (any(lessThan(offset, vec3(0.0)))) {
        graded = max(graded, 0.0);
    }
    graded = pow(graded, power);
    float luma = Rec709Luminance(graded);
    return graded * saturation + luma * (1.0 - saturation);
}
#endif // defined(AGX_LOOK_ACTIVE)

vec3 TonemapAgXBaseFitted(vec3 linear_rec709) {
    // Fold the log offset into the inset. Its positive weights preserve the input floor.
    const float log_scale = exp2(12.47393);
    const vec3 inset_diagonal = vec3(0.80015594, 0.79998255, 0.79997176) * log_scale;
    const vec3 inset_weights = vec3(0.04235195, 0.078433603, 0.079194933) * log_scale;
    vec3 color = max(linear_rec709, 1e-20);
    vec3 inset = color * inset_diagonal + dot(color, inset_weights);
    vec3 x = saturate(log2(inset) / 16.499999);

    // The 5/6 fit maps middle gray to 0.5 in AgX Base encoding.
    vec3 t = x - 10.0 / 16.5;
    vec3 numerator = t + 0.17079962101;
    numerator = numerator * t + 0.5845874664;
    numerator = numerator * t + 0.028974133413;
    numerator = numerator * t + 0.060400955711;

    vec3 denominator = 16.617685977 * t - 22.965865867;
    denominator = denominator * t + 14.521120059;
    denominator = denominator * t - 3.5954216836;
    denominator = denominator * t + 1.3134461693;
    denominator = denominator * t - 0.13737544952;
    denominator = denominator * t + 0.073213279649;
    vec3 encoded = x * numerator / denominator;

#if defined(AGX_LOOK_ACTIVE)
    encoded = AgXBaseFittedLook(encoded);
#endif // defined(AGX_LOOK_ACTIVE)

    // Approximate the inverse of the final pass's FromLinear.
    encoded = saturate(encoded);
    vec3 scale = 0.10788952836 * encoded - 0.03610562646;
    scale = scale * encoded + 0.23397712856;
    scale = scale * encoded + 0.65694461994;
    scale = scale * encoded + 0.03729434961;
    return encoded * scale;
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
