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

// Horizontal prototypes for mips 3..7: target width x mip-2 height, packed in
// the free atlas region below mip 2 and right of the mip-1 tile.
ivec2 GetBloomPrototypeOrigin(ivec2 full_size, int mip) {
    int x = GetBloomMipSize(full_size, 1).x + GetBloomMipOrigin(full_size, mip).x;
    return ivec2(x, GetBloomMipSize(full_size, 2).y);
}

ivec2 GetBloomPrototypeSize(ivec2 full_size, int mip) {
    return ivec2(GetBloomMipSize(full_size, mip).x, GetBloomMipSize(full_size, 2).y);
}

bool BloomMergeTileContains(ivec2 pixel, ivec2 origin, ivec2 size) {
    return all(greaterThanEqual(pixel, origin)) && all(lessThan(pixel, origin + size));
}

// Bloom mips are convex combinations of the non-negative extract, so taps need
// no value clamp; the coordinate clamp keeps the bilinear footprint in-tile.
vec3 LoadBloomDownTap(ivec2 full_size, vec2 src_min, vec2 src_max, ivec2 texel) {
    vec2 index = clamp(vec2(texel), src_min, src_max);
    return textureLod(colortex12, index / vec2(full_size), 0.0).rgb;
}

vec3 SampleBloomDown13(ivec2 full_size, ivec2 src_origin, ivec2 src_size, ivec2 dst_texel) {
    ivec2 center = src_origin + dst_texel * 2 + ivec2(1);
    vec2 src_min = vec2(src_origin) + 0.5;
    vec2 src_max = vec2(src_origin + src_size) - 0.5;

    vec3 result = LoadBloomDownTap(full_size, src_min, src_max, center) * 0.125;
    result += (LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(1, 1))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(-1, 1))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(1, -1))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(-1, -1))) * 0.125;
    result += (LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(2, 0))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(-2, 0))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(0, 2))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(0, -2))) * 0.0625;
    result += (LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(2, 2))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(-2, 2))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(2, -2))
             + LoadBloomDownTap(full_size, src_min, src_max, center + ivec2(-2, -2))) * 0.03125;
    return result;
}

vec3 SampleBloomGaussian(ivec2 full_size, float center, float line, vec2 bounds, bool vertical) {
    vec3 sum = vec3(0.0);
    float weight_sum = 0.0;
    for (int i = 0; i < 3; ++i) {
        float t = -2.5 + 2.0 * float(i);
        float g0 = exp(-0.5 * t * t / 2.25);
        float g1 = exp(-0.5 * (t + 1.0) * (t + 1.0) / 2.25);
        float weight = g0 + g1;
        float offset = t + g1 / weight;
        float pos = clamp(center + offset, bounds.x, bounds.y);
        vec2 coord = vertical ? vec2(line, pos) : vec2(pos, line);
        sum += textureLod(colortex12, coord / vec2(full_size), 0.0).rgb * weight;
        weight_sum += weight;
    }
    return sum / weight_sum;
}

vec3 SampleBloomSymmetricPair(float center, float line, vec2 bounds, float offset, vec2 weights, bool vertical) {
    float weight = weights.x + weights.y;
    float distance = offset + weights.y / weight;
    float left = clamp(center - distance, bounds.x, bounds.y);
    float right = clamp(center + distance, bounds.x, bounds.y);
    vec2 uv0 = (vertical ? vec2(line, left) : vec2(left, line)) * u_view_pixel_size;
    vec2 uv1 = (vertical ? vec2(line, right) : vec2(right, line)) * u_view_pixel_size;
    return (textureLod(colortex12, uv0, 0.0).rgb + textureLod(colortex12, uv1, 0.0).rgb) * weight;
}

// The two cubic pieces join at one stride and taper to zero at two.
// In the interior, each input phase has unit weight, zero centroid error and variance 0.435 before stride normalization.
vec3 SampleBloomCubic(float center, float line, vec2 bounds, int stride, bool vertical) {
    float inv_stride = 1.0 / float(stride);
    vec3 sum = vec3(0.0);
    for (int i = 0; i < stride / 2; ++i) {
        float offset = 2.0 * float(i) + 0.5;
        vec2 phase = (offset + vec2(0.0, 1.0)) * inv_stride;
        vec2 remaining = 1.0 - phase;
        vec2 inner = 0.565 + phase * phase * (0.195 * phase - 0.5425);
        vec2 outer = remaining * remaining * (0.2175 - 0.065 * phase);
        sum += SampleBloomSymmetricPair(center, line, bounds, offset, inner, vertical);
        sum += SampleBloomSymmetricPair(center, line, bounds, offset + float(stride), outer, vertical);
    }
    return sum * inv_stride;
}

bool FilterBloomMip(ivec2 full_size, ivec2 pixel, int mip, bool vertical, out vec4 result) {
    ivec2 prototype = GetBloomPrototypeOrigin(full_size, mip);
    ivec2 origin = vertical ? GetBloomMipOrigin(full_size, mip) : prototype;
    ivec2 size = vertical ? GetBloomMipSize(full_size, mip) : GetBloomPrototypeSize(full_size, mip);
    if (!BloomMergeTileContains(pixel, origin, size)) return false;

    ivec2 local = pixel - origin;
    ivec2 source = vertical ? prototype.yx : GetBloomMipOrigin(full_size, 2);
    ivec2 mip2_size = GetBloomMipSize(full_size, 2);
    if (vertical) local = local.yx;

    int stride = 1 << (mip - 2);
    int extent = vertical ? mip2_size.y : mip2_size.x;
    vec2 bounds = vec2(source.x + 0.5, source.x + extent - 0.5);
    float line = float(source.y + local.y) + 0.5;
    float center = float(source.x) + (float(local.x) + 0.5) * float(stride);
    vec3 bloom = mip == 3
        ? SampleBloomGaussian(full_size, center, line, bounds, vertical)
        : SampleBloomCubic(center, line, bounds, stride, vertical);
    result = vec4(bloom, 0.0);
    return true;
}

// A tent convolved with a two-texel box gives non-negative quadratic weights
// that cancel alternating texels at every subtexel phase.
vec3 SampleBloomQuadratic(ivec2 atlas_size, vec2 screen_texel, int mip) {
    ivec2 origin = GetBloomMipOrigin(atlas_size, mip);
    ivec2 size = GetBloomMipSize(atlas_size, mip);
    vec2 local = screen_texel * (1.0 / float(1 << mip)) - 0.5;
    vec2 base = floor(local);
    vec2 f = local - base;
    vec2 inv_f = 1.0 - f;
    vec2 outer0 = 0.25 * inv_f * inv_f;
    vec2 outer1 = 0.25 * f * f;
    vec2 pair1 = 0.25 + 0.5 * f;
    vec2 pair0 = 1.0 - pair1;

    // Fold adjacent taps before clamping their footprints to the tile.
    vec2 center = vec2(origin) + base + 0.5;
    vec2 tile_min = vec2(origin) + 0.5;
    vec2 tile_max = vec2(origin + size) - 0.5;
    vec2 uv0 = clamp(center - outer0 / pair0, tile_min, tile_max) * u_view_pixel_size;
    vec2 uv1 = clamp(center + 1.0 + outer1 / pair1, tile_min, tile_max) * u_view_pixel_size;

    vec3 row0 = mix(textureLod(colortex12, uv0, 0.0).rgb, textureLod(colortex12, vec2(uv1.x, uv0.y), 0.0).rgb, pair1.x);
    vec3 row1 = mix(textureLod(colortex12, vec2(uv0.x, uv1.y), 0.0).rgb, textureLod(colortex12, uv1, 0.0).rgb, pair1.x);
    return mix(row0, row1, pair1.y);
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
#endif // TAA
    float fog_transmittance = textureLod(colortex11, SceneTextureUV(fog_uv), 0.0).r;
    hdr = mix(hdr, bloom, BLOOMY_FOG_STRENGTH * (1.0 - fog_transmittance));
#endif // defined(BLOOMY_FOG_ACTIVE)
    return hdr + bloom * BLOOM_STRENGTH;
}

#endif // LIB_POST_BLOOM_GLSL
