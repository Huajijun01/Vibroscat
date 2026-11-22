#ifndef LIB_POST_DISPLAY_TONEMAP_GLSL
#define LIB_POST_DISPLAY_TONEMAP_GLSL

#include "/lib/contract/exposure_data.glsl"
#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/render_scale.glsl"
#include "/lib/color/purkinje.glsl"
#include "/lib/color/tonemap.glsl"

// Takes scene-linear Rec.2020 input buffers and returns display-linear Rec.709;
// shared by the composite21 and fused-final callers, which own output jitter and
// the sRGB OETF.
vec3 ApplyDisplayTonemap(vec2 uv) {
    // Motion blur leaves the display color in colortex0; otherwise only in colortex5.
#ifdef MOTION_BLUR
    vec3 hdr = textureLod(colortex0, uv, 0.0).rgb;
#else
    vec3 hdr = textureLod(colortex5, uv, 0.0).rgb;
#endif

#ifdef BLOOM
    // Clamp to tile centers so adjacent atlas tiles cannot bleed in.
    vec2 bloom_uv = uv * 0.5;
    bloom_uv = clamp(bloom_uv, 0.5 * u_view_pixel_size, u_bloom_max_uv);
    vec3 bloom = textureLod(colortex12, bloom_uv, 0.0).rgb * (1.0 / 7.0);
#if defined(BLOOMY_FOG_ACTIVE)
    // The fog scalar lives on the scene grid: remove the current-frame TAA jitter and
    // map into the active render rectangle before sampling.
    vec2 fog_uv = uv;
#ifdef TAA
    fog_uv += u_taa_offset * 0.5;
#endif
    float fog_transmittance = textureLod(colortex11, SceneTextureUV(fog_uv), 0.0).r;
    hdr = mix(hdr, bloom, BLOOMY_FOG_STRENGTH * (1.0 - fog_transmittance));
#endif
    hdr += bloom * BLOOM_STRENGTH;
#endif
    hdr *= exp2(TONEMAP_EXPOSURE);
#ifdef AE
    hdr *= exposure;
#endif
#ifdef PURKINJE_EFFECT
#ifdef AE
    float adapted_key_lum = AE_TARGET_LUMINANCE * exp2(-adapted_exposure_ev);
    hdr = ApplyPurkinjeEffect(hdr, adapted_key_lum);
#endif
#endif
    return Tonemap(hdr);
}

#endif // LIB_POST_DISPLAY_TONEMAP_GLSL
