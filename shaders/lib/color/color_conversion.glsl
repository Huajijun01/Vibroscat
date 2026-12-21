#ifndef LIB_COLOR_COLOR_CONVERSION_GLSL
#define LIB_COLOR_COLOR_CONVERSION_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Transfer-only fits of the sRGB (IEC 61966-2-1) curve, not exact; they apply
// no primary transform.
vec3 ToLinear(vec3 srgb) {
    return srgb * (srgb * (srgb * 0.3144148469 + 0.6674410945) + 0.0181440586);
}

vec3 FromLinear(vec3 linear_rgb) {
    return 1.2404334562 * sqrt(linear_rgb + vec3(0.000515237193)) - (0.2125965772 * linear_rgb + vec3(0.0281563966));
}

// ACES 1.3 AP1 primaries with Bradford D65-to-ACES-white adaptation.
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

#if defined(DIM_OVERWORLD_OR_END)
// Band order is 450/510/580/650 nm. AP1 output stays signed until the caller clips it.
vec3 SpectralToLinearAP1(vec4 spectral_radiance) {
#if defined(WORLD_OVERWORLD)
    // Interpolate radiance / D65 linearly with constant tails. Weights integrate the result
    // against D65 and CIE 1931 2-degree XYZ at 1 nm, with Bradford adaptation to ACES white.
    return vec3(
        dot(spectral_radiance, vec4(3.6077186275, 0.2684454896, 67.2091273427, 45.9618887079)),
        dot(spectral_radiance, vec4(-2.1635691812, 51.1215846323, 53.3408304848, 2.4968639598)),
        dot(spectral_radiance, vec4(72.4574454664, 18.5592784295, 0.7286885383, 0.2305969612)));
#elif defined(WORLD_END)
    // The remnant spectrum and absolute multiple-scattering bake share this basis.
    return vec3(dot(spectral_radiance, vec4(6.2150463339, -13.4526533357, 67.9448384385, 30.8899807983)),
        dot(spectral_radiance, vec4(-6.8327365913, 59.7903923298, 43.3062828201, -1.0604636962)),
        dot(spectral_radiance, vec4(85.2097132186, 10.6012057712, 0.3609884736, 0.1531643845)));
#endif // defined(WORLD_OVERWORLD)
}

vec3 SpectralToLinearSRGB(vec4 spectral_radiance) {
    return LINEAR_AP1_TO_REC709 * SpectralToLinearAP1(spectral_radiance);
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

// A wavelength-independent fraction must retain its value in all three channels.
vec3 SpectralFractionToLinearAP1(vec4 x) {
    return SpectralToLinearAP1(saturate(x)) / SpectralToLinearAP1(vec4(1.0));
}
#endif // defined(DIM_OVERWORLD_OR_END)

// History-space compression, not a display transform; fitted to the default AgX gray response.
// FastTonemap and FastInvTonemap must keep identical constants to stay exact inverses.
vec3 FastTonemap(vec3 x) {
    return x / (0.933936 * x + 0.635090);
}

vec3 FastInvTonemap(vec3 y) {
    return 0.635090 * y / (1.0 - 0.933936 * y);
}

// TAA history round-trip; HDRDecompress is its exact inverse.
vec3 HDRCompress(vec3 x) {
    return sqrt(FastTonemap(x));
}

vec3 HDRDecompress(vec3 y) {
    return FastInvTonemap(y * y);
}

#endif // LIB_COLOR_COLOR_CONVERSION_GLSL
