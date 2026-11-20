#ifndef LIB_ATMOSPHERE_SPECTRAL_GLSL
#define LIB_ATMOSPHERE_SPECTRAL_GLSL

#include "/lib/core/math_scalar.glsl"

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
    return saturate(SpectralToLinearSRGB(saturate(t) * safe_light)
        / max(white, vec3(1.0e-4)));
}

// Same white-target contract as TransmittanceToLinearSRGB, projected to Rec.2020.
vec3 TransmittanceToLinearRec2020(vec4 t, vec4 light) {
    vec4 safe_light = max(light, vec4(1.0e-4));
    vec3 white = SpectralToLinearRec2020(safe_light);
    return saturate(SpectralToLinearRec2020(saturate(t) * safe_light)
        / max(white, vec3(1.0e-4)));
}

// Neutral spectrum maps to white (same convention as TransmittanceToLinearRec2020); the matrix
// white point is folded into per-channel reciprocal multiplies. The caller owns saturation.
vec3 SpectralFractionToLinearRec2020(vec4 x) {
    return SpectralToLinearRec2020(saturate(x))
        * vec3(0.0109292474551, 0.0105032203847, 0.0103759045106);
}

#endif // LIB_ATMOSPHERE_SPECTRAL_GLSL
