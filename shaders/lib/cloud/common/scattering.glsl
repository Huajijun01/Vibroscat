#ifndef LIB_CLOUD_COMMON_SCATTERING_GLSL
#define LIB_CLOUD_COMMON_SCATTERING_GLSL

// Isotropized orders past the first: fms / (1 - fms); albedo < 1 bounds the series.
// (1 - a) + a * unscattered, not 1 - fms: subtracting rounded fms loses the high-tau term.
float CloudIsotropicSeries(float reference_optical_depth, float saturation_albedo) {
    float ms_unscattered = exp2(-max(reference_optical_depth, 0.0));
    float ms_fms = saturation_albedo * (1.0 - ms_unscattered);
    float ms_remaining = (1.0 - saturation_albedo) + saturation_albedo * ms_unscattered;
    return ms_fms / ms_remaining;
}

#endif // LIB_CLOUD_COMMON_SCATTERING_GLSL
