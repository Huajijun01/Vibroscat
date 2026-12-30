#ifndef LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL

#include "/lib/core/math_scalar.glsl"

vec3 TonemapAgXBaseFitted(vec3 linear_rec709) {
    const vec3 inset_diagonal = vec3(0.80015594, 0.79998255, 0.79997176);
    const vec3 inset_weights = vec3(0.04235195, 0.078433603, 0.079194933);
    vec3 color = max(linear_rec709, 0.0);
    vec3 inset = color * inset_diagonal + dot(color, inset_weights);
    vec3 t = saturate((log2(max(inset, 2e-10)) + 12.47393) / 16.499999) - 0.75;

    // The 4/6 fit includes the inverse of FromLinear so the final pass reproduces the AgX Base sRGB curve.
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
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_AGX_BASE_FITTED_GLSL
