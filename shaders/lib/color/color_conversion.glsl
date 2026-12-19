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

// ACES 1.3 AP1 primaries with Bradford D65-to-ACES-white adaptation (ACESlib RGB-to-RGB).
const mat3 LINEAR_REC709_TO_AP1 = mat3(
    vec3(0.6130974024, 0.0701937225, 0.0206155929),
    vec3(0.3395231462, 0.9163538791, 0.1095697729),
    vec3(0.0473794514, 0.0134523985, 0.8698146342));

const mat3 LINEAR_AP1_TO_REC709 = mat3(
    vec3(1.7050509927, -0.1302564175, -0.0240033568),
    vec3(-0.6217921207, 1.1408047366, -0.1289689761),
    vec3(-0.0832588720, -0.0105483191, 1.1529723329));

// GT7 consumes native linear Rec.2020 and returns display-linear Rec.709.
const mat3 LINEAR_AP1_TO_REC2020 = mat3(
    vec3(1.0258247477, -0.0022343695, -0.0050133515),
    vec3(-0.0200531908, 1.0045865019, -0.0252900718),
    vec3(-0.0057715568, -0.0023521324, 1.0303034233));

const mat3 LINEAR_REC2020_TO_REC709 = mat3(
    vec3(1.6604910, -0.1245505, -0.0181508),
    vec3(-0.5876411, 1.1328999, -0.1005789),
    vec3(-0.0728499, -0.0083494, 1.1187297));

// ACES 1.3 AP1 RGB-to-XYZ; ACES white point.
const mat3 LINEAR_AP1_TO_XYZ = mat3(
    vec3(0.6624541811, 0.2722287168, -0.0055746495),
    vec3(0.1340042065, 0.6740817658, 0.0040607335),
    vec3(0.1561876870, 0.0536895174, 1.0103391003));

// Decodes sRGB-encoded authored color into scene-linear AP1.
vec3 DecodeSRGBToScene(vec3 srgb) {
    return LINEAR_REC709_TO_AP1 * ToLinear(srgb);
}

// AP1 Y.
float Luminance(vec3 c) {
    return dot(c, vec3(0.2722287168, 0.6740817658, 0.0536895174));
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

// Spectral -> linear AP1, rows precomposed so each projection is three dot products;
// outputs are signed linear values, clamped only by the caller.
vec3 SpectralToLinearAP1(vec4 spectral_radiance) {
    return vec3(dot(spectral_radiance, vec4(6.2150463339, -13.4526533357, 67.9448384385, 30.8899807983)),
        dot(spectral_radiance, vec4(-6.8327365913, 59.7903923298, 43.3062828201, -1.0604636962)),
        dot(spectral_radiance, vec4(85.2097132186, 10.6012057712, 0.3609884736, 0.1531643845)));
}

// Calibrated projector: the white-balance diagonal composed between the spectral matrix and the
// AP1 primary transform; keeps the ATM_EXPOSURE lighting calibration.
vec3 SpectralToLinearAP1WhiteBalanced(vec4 spectral_radiance) {
    return vec3(dot(spectral_radiance, vec4(6.8101778143, -21.7390484698, 78.2492002611, 37.4208628106)),
        dot(spectral_radiance, vec4(-6.5375495525, 56.5926753382, 43.1880234933, -0.1441327576)),
        dot(spectral_radiance, vec4(76.7837738019, 9.6572046937, 1.1442802563, 0.4282685266)));
}

// T = 1 maps to white under the incident light spectrum; pass equal-energy for unknown light.
vec3 TransmittanceToLinearSRGB(vec4 t, vec4 light) {
    vec4 safe_light = max(light, vec4(1.0e-4));
    vec3 white = SpectralToLinearSRGB(safe_light);
    return saturate(SpectralToLinearSRGB(saturate(t) * safe_light) / max(white, vec3(1.0e-4)));
}

// Same white-target contract as TransmittanceToLinearSRGB, projected to AP1.
vec3 TransmittanceToLinearAP1(vec4 t, vec4 light) {
    vec4 safe_light = max(light, vec4(1.0e-4));
    vec3 white = SpectralToLinearAP1(safe_light);
    return saturate(SpectralToLinearAP1(saturate(t) * safe_light) / max(white, vec3(1.0e-4)));
}

// Neutral spectrum maps to white (same convention as TransmittanceToLinearAP1); the matrix
// white point is folded into per-channel reciprocal multiplies. The caller owns saturation.
vec3 SpectralFractionToLinearAP1(vec4 x) {
    return SpectralToLinearAP1(saturate(x)) * vec3(0.0109173628280, 0.0105038182844, 0.0103815131493);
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
