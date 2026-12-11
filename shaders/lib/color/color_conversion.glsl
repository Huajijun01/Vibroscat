#ifndef LIB_COLOR_COLOR_CONVERSION_GLSL
#define LIB_COLOR_COLOR_CONVERSION_GLSL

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

// Spectral -> linear sRGB over quadrature nodes 450/510/580/650 nm;
// weights refitted for the pack's display fit.
vec3 SpectralToLinearSRGB(vec4 spectral_radiance) {
    return vec3(dot(spectral_radiance, vec4(7.75104809, -60.9972992, 88.8918533, 53.3156281)),
        dot(spectral_radiance, vec4(-9.50318718, 69.8496323, 40.5499535, -5.23501587)),
        dot(spectral_radiance, vec4(98.9764709, 4.83470011, -6.79986143, -0.428102016)));
}

// Display white balance: each channel gained by Y(solar) / S(solar) (Rec.709 luminance), not a
// Bradford adaptation; normalizing to Y = 175.79 keeps the ATM_EXPOSURE lighting calibration.
const vec3 SRGB_WHITE_BALANCE = vec3(1.19774342, 0.963369071, 0.901317656);

// Spectral -> linear Rec.2020, rows precomposed so each projection is three dot products;
// outputs are signed linear values, clamped only by the caller.
vec3 SpectralToLinearRec2020(vec4 spectral_radiance) {
    return vec3(dot(spectral_radiance, vec4(6.0207775983, -15.0602410856, 68.8289826989, 31.7080888447)),
        dot(spectral_radiance, vec4(-7.0783876903, 60.0697434560, 43.3522454509, -1.1347068611)),
        dot(spectral_radiance, vec4(87.9335058141, 9.4778002078, -1.0639267908, 0.0297606107)));
}

// Calibrated projector: the white-balance diagonal composed between the spectral matrix and the
// primary transform; keeps the ATM_EXPOSURE lighting calibration.
vec3 SpectralToLinearRec2020WhiteBalanced(vec4 spectral_radiance) {
    return vec3(dot(spectral_radiance, vec4(6.6739892029, -23.4910574653, 79.3973028807, 38.3876661356)),
        dot(spectral_radiance, vec4(-6.7633574243, 56.8780952801, 43.2085777387, -0.2294125416)),
        dot(spectral_radiance, vec4(79.2417821651, 8.6276062364, -0.3055678266, 0.2572852585)));
}

// T = 1 maps to white under the incident light spectrum; pass equal-energy for unknown light.
vec3 TransmittanceToLinearSRGB(vec4 t, vec4 light) {
    vec4 safe_light = max(light, vec4(1.0e-4));
    vec3 white = SpectralToLinearSRGB(safe_light);
    return saturate(SpectralToLinearSRGB(saturate(t) * safe_light) / max(white, vec3(1.0e-4)));
}

// Same white-target contract as TransmittanceToLinearSRGB, projected to Rec.2020.
vec3 TransmittanceToLinearRec2020(vec4 t, vec4 light) {
    vec4 safe_light = max(light, vec4(1.0e-4));
    vec3 white = SpectralToLinearRec2020(safe_light);
    return saturate(SpectralToLinearRec2020(saturate(t) * safe_light) / max(white, vec3(1.0e-4)));
}

// Neutral spectrum maps to white (same convention as TransmittanceToLinearRec2020); the matrix
// white point is folded into per-channel reciprocal multiplies. The caller owns saturation.
vec3 SpectralFractionToLinearRec2020(vec4 x) {
    return SpectralToLinearRec2020(saturate(x)) * vec3(0.0109292474551, 0.0105032203847, 0.0103759045106);
}

// History-space compression, not a display DRT; fitted to the GT7 gray response.
// FastTonemap and FastInvTonemap must keep identical constants to stay exact inverses.
vec3 FastTonemap(vec3 x) {
    return x / (0.951067 * x + 0.344568);
}

vec3 FastInvTonemap(vec3 y) {
    return 0.344568 * y / (1.0 - 0.951067 * y);
}

// TAA history round-trip; HDRDecompress is its exact inverse.
vec3 HDRCompress(vec3 x) {
    return sqrt(FastTonemap(x));
}

vec3 HDRDecompress(vec3 y) {
    return FastInvTonemap(y * y);
}

#endif // LIB_COLOR_COLOR_CONVERSION_GLSL
