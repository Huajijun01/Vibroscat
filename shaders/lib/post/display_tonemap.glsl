#ifndef LIB_POST_DISPLAY_TONEMAP_GLSL
#define LIB_POST_DISPLAY_TONEMAP_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/ssbo/exposure_data.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/color/tonemap/tonemap_dispatch.glsl"

vec3 ApplyPurkinjeEffect(vec3 color, float adaptation_luma) {
    float key = max(adaptation_luma, 1.0e-6);
    float rod_weight = saturate((log2(PURKINJE_PHOTOPIC_KEY) - log2(key)) / (log2(PURKINJE_PHOTOPIC_KEY) - log2(PURKINJE_SCOTOPIC_KEY)));
    rod_weight *= PURKINJE_STRENGTH;
    if (rod_weight <= 0.0) {
        return color;
    }

    vec3 xyz = LINEAR_REC2020_TO_XYZ * max(color, vec3(0.0));
    float scotopic_factor = 1.33 * (1.0 + (xyz.y + xyz.z) / max(xyz.x, 1.0e-6)) - 1.68;
    float scotopic_luminance = xyz.y * max(scotopic_factor, 0.0);
    vec3 rod_color = scotopic_luminance * (PURKINJE_TINT / Luminance(PURKINJE_TINT));

    float cone_takeover = exp2(-Luminance(color) / PURKINJE_CONE_LUMINANCE);
    return mix(color, rod_color, rod_weight * cone_takeover);
}

// Motion blur leaves the display color in colortex0; otherwise only in colortex5.
vec3 SampleSceneColor(vec2 uv) {
#ifdef MOTION_BLUR
    return textureLod(colortex0, uv, 0.0).rgb;
#else
    return textureLod(colortex5, uv, 0.0).rgb;
#endif // MOTION_BLUR
}

// Takes scene-linear Rec.2020 input and returns display-linear Rec.709; shared
// by composite22 and the fused-final path, which own output jitter and the
// sRGB OETF.
vec3 ApplyDisplayTonemap(vec3 hdr) {
    hdr *= exp2(TONEMAP_EXPOSURE);
#ifdef AE
    hdr *= exposure;
#endif // AE
#ifdef PURKINJE_EFFECT
#ifdef AE
    float adapted_key_lum = AE_TARGET_LUMINANCE * exp2(-adapted_exposure_ev);
    hdr = ApplyPurkinjeEffect(hdr, adapted_key_lum);
#endif // AE
#endif // PURKINJE_EFFECT
    return Tonemap(hdr);
}

#endif // LIB_POST_DISPLAY_TONEMAP_GLSL
