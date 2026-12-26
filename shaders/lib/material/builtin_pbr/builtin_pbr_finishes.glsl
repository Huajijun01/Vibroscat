#ifndef LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_FINISHES_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_FINISHES_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/material/builtin_pbr/builtin_pbr_common.glsl"

// Shared constant finishes across the resolver's compiled variants.
const vec4 BUILTIN_FINISH_001 = vec4(0.08, BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_002 = vec4(0.09, BUILTIN_DIELECTRIC_SELECTOR(5.0), 0.0, 98.0); // 1 uses
const vec4 BUILTIN_FINISH_003 = vec4(0.1, BUILTIN_DIELECTRIC_SELECTOR(5.0), 0.0, 98.0); // 1 uses
const vec4 BUILTIN_FINISH_004 = vec4(0.12, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_005 = vec4(0.2, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.42, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_006 = vec4(0.22, BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.0, 92.0); // 1 uses
const vec4 BUILTIN_FINISH_007 = vec4(0.25, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.67, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_008 = vec4(0.25, BUILTIN_DIELECTRIC_SELECTOR(14.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_009 = vec4(0.3, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_010 = vec4(0.3, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.9, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_011 = vec4(0.3, BUILTIN_DIELECTRIC_SELECTOR(13.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_012 = vec4(0.35, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.84, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_013 = vec4(0.35, 1.0, 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_014 = vec4(0.37, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_015 = vec4(0.37, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 65.0); // 1 uses
const vec4 BUILTIN_FINISH_016 = vec4(0.4, 1.0, 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_017 = vec4(0.45, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 3 uses
const vec4 BUILTIN_FINISH_018 = vec4(0.45, BUILTIN_DIELECTRIC_SELECTOR(14.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_019 = vec4(0.5, BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_020 = vec4(0.5, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_021 = vec4(0.5, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.9, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_022 = vec4(0.58, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_023 = vec4(0.6, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_024 = vec4(0.6, BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_025 = vec4(0.61, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_026 = vec4(0.65, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 65.0); // 1 uses
const vec4 BUILTIN_FINISH_027 = vec4(0.66, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_028 = vec4(0.67, BUILTIN_DIELECTRIC_SELECTOR(10.0), ORE_SPECKLE_EMISSION, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_029 = vec4(0.7, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 5 uses
const vec4 BUILTIN_FINISH_030 = vec4(0.7, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.3, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_031 = vec4(0.7, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.4, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_032 = vec4(0.72, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 4 uses
const vec4 BUILTIN_FINISH_033 = vec4(0.72, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 65.0); // 1 uses
const vec4 BUILTIN_FINISH_034 = vec4(0.72, BUILTIN_DIELECTRIC_SELECTOR(10.0), ORE_SPECKLE_EMISSION, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_035 = vec4(0.75, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_036 = vec4(0.765, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_037 = vec4(0.78, BUILTIN_DIELECTRIC_SELECTOR(5.0), 0.0, 90.0); // 2 uses
const vec4 BUILTIN_FINISH_038 = vec4(0.78, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_039 = vec4(0.78, BUILTIN_DIELECTRIC_SELECTOR(10.0), ORE_SPECKLE_EMISSION, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_040 = vec4(0.8, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_041 = vec4(0.82, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 2 uses
const vec4 BUILTIN_FINISH_042 = vec4(0.84, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_043 = vec4(0.85, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_044 = vec4(0.86, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_045 = vec4(0.87, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 3 uses
const vec4 BUILTIN_FINISH_046 = vec4(0.89, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_047 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 8 uses
const vec4 BUILTIN_FINISH_048 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 170.0); // 12 uses
const vec4 BUILTIN_FINISH_049 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.42, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_050 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.6, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_051 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.84, 0.0); // 1 uses
const vec4 BUILTIN_FINISH_052 = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.9, 0.0); // 10 uses
const vec4 BUILTIN_FINISH_053 = vec4(0.97, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); // 1 uses

// Roughness and emission ramps over byte-space albedo features.
float BuiltinRampLuma(vec3 albedo_srgb, float y0, float y1, float x0, float x1) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return mix(y0, y1, LinearRemap(Rec709Luminance(builtin_rgb), x0, x1));
}
float BuiltinRampValue(vec3 albedo_srgb, float y0, float y1, float x0, float x1) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return mix(y0, y1, LinearRemap(max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b), x0, x1));
}
float BuiltinRampRB(vec3 albedo_srgb, float y0, float y1, float x0, float x1) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return mix(y0, y1, LinearRemap(builtin_rgb.r - builtin_rgb.b, x0, x1));
}

// Pixel masks over byte-space albedo features.
bool BuiltinMask01(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g >= 128.0;
}
bool BuiltinMask02(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.g >= 15.0;
}
bool BuiltinMask03(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma >= 110.0;
}
bool BuiltinMask04(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return (builtin_rgb.r - builtin_rgb.g >= 60.0 && builtin_rgb.g >= 80.0 && builtin_rgb.b >= 20.0);
}
bool BuiltinMask05(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return builtin_value >= 150.0;
}
bool BuiltinMask06(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return builtin_chroma <= 20.0;
}
bool BuiltinMask07(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return (builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0);
}
bool BuiltinMask08(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return (((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0);
}
bool BuiltinMask09(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.r >= -22.0;
}
bool BuiltinMask10(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma >= 206.0;
}
bool BuiltinMask11(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return (builtin_chroma >= 120.0 && builtin_luma >= 117.0);
}
bool BuiltinMask12(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.b <= 40.0;
}
bool BuiltinMask13(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.r <= -55.0;
}
bool BuiltinMask14(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.r >= 5.0;
}
bool BuiltinMask15(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma >= 180.0;
}
bool BuiltinMask16(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma <= 80.0;
}
bool BuiltinMask17(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return (builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0));
}
bool BuiltinMask18(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.r >= 8.0;
}
bool BuiltinMask19(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.b >= 40.0;
}
bool BuiltinMask20(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return builtin_chroma >= 60.0;
}
bool BuiltinMask21(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.g <= -65.0;
}
bool BuiltinMask22(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.g <= -70.0;
}
bool BuiltinMask23(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.g - builtin_rgb.r >= 20.0;
}
bool BuiltinMask24(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.g >= 120.0;
}
bool BuiltinMask25(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.b - builtin_rgb.r >= 80.0;
}
bool BuiltinMask26(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma >= 140.0;
}
bool BuiltinMask27(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return builtin_chroma >= 120.0;
}
bool BuiltinMask28(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return builtin_chroma >= 150.0;
}
bool BuiltinMask29(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.b - builtin_rgb.r >= 70.0;
}
bool BuiltinMask30(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return (builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0);
}
bool BuiltinMask31(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.r - builtin_rgb.g >= 50.0;
}
bool BuiltinMask32(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    return builtin_luma >= 150.0;
}
bool BuiltinMask33(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    return builtin_rgb.b - builtin_rgb.r >= 40.0;
}
bool BuiltinMask34(vec3 albedo_srgb) {
    vec3 builtin_rgb = albedo_srgb * 255.0;
    float builtin_luma = Rec709Luminance(builtin_rgb);
    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
    return (builtin_chroma >= 150.0 || builtin_luma >= 220.0);
}

#endif // LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_FINISHES_GLSL
