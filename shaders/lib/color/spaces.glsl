#ifndef LIB_COLOR_SPACES_GLSL
#define LIB_COLOR_SPACES_GLSL

#include "/lib/core/math_scalar.glsl"

// Transfer-only fits of the sRGB (IEC 61966-2-1) curve, not exact; they apply
// no primary transform.
vec3 ToLinear(vec3 srgb) {
    return srgb * (srgb * (srgb * 0.3144148469 + 0.6674410945) + 0.0181440586);
}

vec3 FromLinear(vec3 linear_rgb) {
    return 1.2404334562 * sqrt(linear_rgb + vec3(0.000515237193)) - (0.2125965772 * linear_rgb + vec3(0.0281563966));
}

// D65 primary transforms; no additional chromatic adaptation.
const mat3 LINEAR_REC709_TO_REC2020 = mat3(
    vec3(0.6274039, 0.0690973, 0.0163914),
    vec3(0.3292830, 0.9195404, 0.0880133),
    vec3(0.0433131, 0.0113623, 0.8955953));

const mat3 LINEAR_REC2020_TO_REC709 = mat3(
    vec3(1.6604910, -0.1245505, -0.0181508),
    vec3(-0.5876411, 1.1328999, -0.1005789),
    vec3(-0.0728499, -0.0083494, 1.1187297));

// D65 white point.
const mat3 LINEAR_REC2020_TO_XYZ = mat3(
    vec3(0.6369580483, 0.2627002120, 0.0000000000),
    vec3(0.1446169036, 0.6779980715, 0.0280726930),
    vec3(0.1688809752, 0.0593017165, 1.0609850577));

// Decodes sRGB-encoded authored color into scene-linear Rec.2020.
vec3 DecodeSRGBToScene(vec3 srgb) {
    return LINEAR_REC709_TO_REC2020 * ToLinear(srgb);
}

// Rec.2020 Y.
float Luminance(vec3 c) {
    return dot(c, vec3(0.2627002120, 0.6779980715, 0.0593017165));
}

// Rec.709 luminance for display-linear values.
float Rec709Luminance(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

vec3 RGBToHSV(vec3 color) {
    float maximum = max(color.r, max(color.g, color.b));
    float minimum = min(color.r, min(color.g, color.b));
    float chroma = maximum - minimum;
    float hue = 0.0;
    if (chroma > 1.0e-7) {
        if (maximum == color.r)
            hue = (color.g - color.b) / chroma;
        else if (maximum == color.g)
            hue = (color.b - color.r) / chroma + 2.0;
        else
            hue = (color.r - color.g) / chroma + 4.0;
        hue = fract(hue / 6.0);
    }
    float saturation = maximum > 1.0e-7 ? chroma / maximum : 0.0;
    return vec3(hue, saturation, maximum);
}

vec3 HSVToRGB(vec3 hsv) {
    vec3 primary = saturate(abs(fract(hsv.x + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0);
    return hsv.z * mix(vec3(1.0), primary, hsv.y);
}

#endif // LIB_COLOR_SPACES_GLSL
