#ifndef LIB_COLOR_TONEMAP_TONEMAP_DISPATCH_GLSL
#define LIB_COLOR_TONEMAP_TONEMAP_DISPATCH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/color/tonemap/tonemap_aces2_fit.glsl"
#include "/lib/color/tonemap/tonemap_aces_hill_fit.glsl"
#include "/lib/color/tonemap/tonemap_aces_narkowicz_fit.glsl"
#if TONEMAP_MODE == 13
#include "/lib/color/tonemap/tonemap_agx_stylized_fit.glsl"
#elif TONEMAP_MODE == 16
#include "/lib/color/tonemap/tonemap_agx_base_fit.glsl"
#endif // TONEMAP_MODE == 13
#include "/lib/color/tonemap/tonemap_gt7.glsl"
#include "/lib/color/tonemap/tonemap_hable.glsl"
#include "/lib/color/tonemap/tonemap_hejl2015.glsl"
#include "/lib/color/tonemap/tonemap_lpm.glsl"
#include "/lib/color/tonemap/tonemap_opendrt.glsl"
#include "/lib/color/tonemap/tonemap_opendrt_standard_fit.glsl"
#include "/lib/color/tonemap/tonemap_uchimura.glsl"


// Takes scene-linear AP1, returns display-linear Rec.709.
vec3 Tonemap(vec3 linear_rgb) {
#if TONEMAP_MODE == 3
    return TonemapOpenDRT(linear_rgb);
#elif TONEMAP_MODE == 4
    return TonemapLPM(LINEAR_AP1_TO_REC709 * linear_rgb);
#elif TONEMAP_MODE == 6
    return TonemapACESHillFit(linear_rgb);
#elif TONEMAP_MODE == 7
    return TonemapHable(max(LINEAR_AP1_TO_REC709 * linear_rgb, vec3(0.0)));
#elif TONEMAP_MODE == 8
    return TonemapACESNarkowiczFit(max(LINEAR_AP1_TO_REC709 * linear_rgb, vec3(0.0)) * 0.6);
#elif TONEMAP_MODE == 10
    return TonemapHejl2015(max(LINEAR_AP1_TO_REC709 * linear_rgb, vec3(0.0)) * 0.7);
#elif TONEMAP_MODE == 13
    return TonemapAgXStylizedFit(LINEAR_AP1_TO_REC709 * linear_rgb);
#elif TONEMAP_MODE == 14
    return TonemapACES2Fit(linear_rgb);
#elif TONEMAP_MODE == 15
    return TonemapOpenDRTStandardFit(linear_rgb);
#elif TONEMAP_MODE == 16
    return TonemapAgXBaseFit(LINEAR_AP1_TO_REC709 * linear_rgb);
#elif TONEMAP_MODE == 17
    return TonemapUchimura(max(LINEAR_AP1_TO_REC709 * linear_rgb, vec3(0.0)));
#else
    return TonemapGT7(LINEAR_AP1_TO_REC2020 * linear_rgb);
#endif // TONEMAP_MODE == 3
}

#endif // LIB_COLOR_TONEMAP_TONEMAP_DISPATCH_GLSL
