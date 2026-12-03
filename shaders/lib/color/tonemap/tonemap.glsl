#ifndef LIB_COLOR_TONEMAP_TONEMAP_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/color/tonemap/tonemap_aces_filmic.glsl"
#include "/lib/color/tonemap/tonemap_aces_fitted.glsl"
#include "/lib/color/tonemap/tonemap_agx.glsl"
#include "/lib/color/tonemap/tonemap_gt7.glsl"
#include "/lib/color/tonemap/tonemap_hable.glsl"
#include "/lib/color/tonemap/tonemap_hejl2015.glsl"
#include "/lib/color/tonemap/tonemap_lpm.glsl"
#include "/lib/color/tonemap/tonemap_opendrt.glsl"


// Takes scene-linear Rec.2020, returns display-linear Rec.709.
vec3 Tonemap(vec3 linear_rgb) {
#if TONEMAP_MODE == 0
    return TonemapAGX(LINEAR_REC2020_TO_REC709 * linear_rgb);
#elif TONEMAP_MODE == 3
    return TonemapOpenDRT(linear_rgb);
#elif TONEMAP_MODE == 4
    return TonemapLPM(LINEAR_REC2020_TO_REC709 * linear_rgb);
#elif TONEMAP_MODE == 6
    return TonemapACESFitted(linear_rgb);
#elif TONEMAP_MODE == 7
    return TonemapHable(max(LINEAR_REC2020_TO_REC709 * linear_rgb, vec3(0.0)));
#elif TONEMAP_MODE == 8
    return TonemapACESFilmic(max(LINEAR_REC2020_TO_REC709 * linear_rgb, vec3(0.0)) * 0.6);
#elif TONEMAP_MODE == 10
    return TonemapHejl2015(max(LINEAR_REC2020_TO_REC709 * linear_rgb, vec3(0.0)) * 0.7);
#else
    return TonemapGT7(linear_rgb);
#endif // TONEMAP_MODE == 0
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

#endif // LIB_COLOR_TONEMAP_TONEMAP_GLSL
