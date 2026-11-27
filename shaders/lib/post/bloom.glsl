#ifndef LIB_POST_BLOOM_GLSL
#define LIB_POST_BLOOM_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/render_scale.glsl"

ivec2 GetBloomMipSize(ivec2 full_size, int mip) {
    return (full_size + (1 << mip) - 1) >> mip;
}

ivec2 GetBloomMipOrigin(ivec2 full_size, int mip) {
    ivec2 half_size = GetBloomMipSize(full_size, 1);
    switch (mip) {
        case 1: return ivec2(0);
        case 2: return ivec2(half_size.x, 0);
        case 3: return ivec2(0, half_size.y);
        case 4: return ivec2(GetBloomMipSize(full_size, 3).x, half_size.y);
        case 5: return ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x, half_size.y);
        case 6: return ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x
                          + GetBloomMipSize(full_size, 5).x, half_size.y);
        case 7: return ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x
                          + GetBloomMipSize(full_size, 5).x + GetBloomMipSize(full_size, 6).x, half_size.y);
    }
    return ivec2(0);
}

// Horizontal blur strips sit below the standard mip 3-7 row and use mip 2's
// height. Their x offsets are the cumulative widths of mip 3..(mip-1).
ivec2 GetBloomHorizontalOrigin(ivec2 full_size, int mip) {
    ivec2 mip3_origin = GetBloomMipOrigin(full_size, 3);
    ivec2 mip3_size = GetBloomMipSize(full_size, 3);
    int offset_x = 0;
    for (int current = 3; current < mip; ++current) {
        offset_x += GetBloomMipSize(full_size, current).x;
    }
    return ivec2(offset_x, mip3_origin.y + mip3_size.y);
}

// Adds the reconstructed bloom tile to a scene-linear colour. The tile is the
// half-resolution mip-1 band; its texel centres are clamped so neighbouring
// atlas tiles cannot bleed in.
vec3 ApplyBloom(vec2 uv, vec3 hdr) {
    vec2 bloom_uv = clamp(uv * 0.5, 0.5 * u_view_pixel_size, u_bloom_max_uv);
    vec3 bloom = textureLod(colortex12, bloom_uv, 0.0).rgb;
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
    return hdr + bloom * BLOOM_STRENGTH;
}

#endif // LIB_POST_BLOOM_GLSL
