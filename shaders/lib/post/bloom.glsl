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
    ivec2 origin = ivec2(GetBloomMipSize(full_size, 1).x, GetBloomMipSize(full_size, 2).y);
    switch (mip) {
        case 3: return origin;
        case 4: return origin + ivec2(GetBloomMipSize(full_size, 3).x, 0);
        case 5: return origin + ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x, 0);
        case 6: return origin + ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x
                                    + GetBloomMipSize(full_size, 5).x, 0);
        case 7: return origin + ivec2(GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x
                                    + GetBloomMipSize(full_size, 5).x + GetBloomMipSize(full_size, 6).x, 0);
    }
    return origin;
}

ivec2 GetBloomPrototypeSize(ivec2 full_size, int mip) {
    return ivec2(GetBloomMipSize(full_size, mip).x, GetBloomMipSize(full_size, 2).y);
}

// Raster bounds of the finished tiles and the prototype band. One merged pass
// covers the whole union and discards the gaps.
void GetBloomMergeBounds(ivec2 full_size, out ivec2 min_texel, out ivec2 max_texel) {
    min_texel = GetBloomMipOrigin(full_size, 1);
    max_texel = min_texel + GetBloomMipSize(full_size, 1);
    for (int mip = 2; mip <= 7; ++mip) {
        ivec2 origin = GetBloomMipOrigin(full_size, mip);
        ivec2 size = GetBloomMipSize(full_size, mip);
        min_texel = min(min_texel, origin);
        max_texel = max(max_texel, origin + size);
    }

    ivec2 proto_origin = GetBloomPrototypeOrigin(full_size, 3);
    ivec2 proto_end = proto_origin + ivec2(
        GetBloomMipSize(full_size, 3).x + GetBloomMipSize(full_size, 4).x
        + GetBloomMipSize(full_size, 5).x + GetBloomMipSize(full_size, 6).x
        + GetBloomMipSize(full_size, 7).x,
        GetBloomMipSize(full_size, 2).y);
    min_texel = min(min_texel, proto_origin);
    max_texel = max(max_texel, proto_end);
}

bool BloomMergeTileContains(ivec2 pixel, ivec2 origin, ivec2 size) {
    return all(greaterThanEqual(pixel, origin)) && all(lessThan(pixel, origin + size));
}

vec3 CopyBloomMipTexel(ivec2 texel) {
    return texelFetch(colortex12, texel, 0).rgb;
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

// The caller clamps the varying coordinate to the tile; the fixed axis always
// lands on a tile texel centre.
vec3 LoadBloomGaussTap(ivec2 full_size, vec2 coord) {
    return textureLod(colortex12, coord / vec2(full_size), 0.0).rgb;
}

// One bilinear fetch carries the adjacent Gaussian taps t and t + 1: the pair
// weight is their sum and the fetch position is their weighted midpoint.
void BloomGaussPair(float t, float sigma2, out float offset, out float weight) {
    float g0 = exp(-0.5 * t * t / sigma2);
    float g1 = exp(-0.5 * (t + 1.0) * (t + 1.0) / sigma2);
    weight = g0 + g1;
    offset = t + g1 / weight;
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

vec3 SampleBloomPhaseNormalizedGaussian(float center, float line, vec2 bounds, int stride, bool vertical) {
    float inv_stride = 1.0 / float(stride);
    vec3 sum = vec3(0.0);
    for (int i = 0; i < stride / 4; ++i) {
        float offset = 2.0 * float(i) + 0.5;
        vec2 phase = (offset + vec2(0.0, 1.0)) * inv_stride;
        vec2 phase_squared = phase * phase;

        // Fits to the normalized truncated Gaussian. The two sides sum to one minus the middle at every phase.
        vec2 middle = 0.54876090 + phase_squared * (-0.38969472 + 0.15615466 * phase_squared);
        vec2 side_delta = phase * (-0.40108465 + phase_squared * (0.07472081 - 0.01140816 * phase_squared));
        vec2 side_mean = 0.5 - 0.5 * middle;

        sum += SampleBloomSymmetricPair(center, line, bounds, offset, middle, vertical);
        sum += SampleBloomSymmetricPair(center, line, bounds, offset - float(stride), side_mean - side_delta, vertical);
        sum += SampleBloomSymmetricPair(center, line, bounds, offset + float(stride), side_mean + side_delta, vertical);
    }
    return sum * inv_stride;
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

vec3 SampleBloomLinear(ivec2 atlas_size, vec2 screen_texel, int mip) {
    ivec2 origin = GetBloomMipOrigin(atlas_size, mip);
    ivec2 size = GetBloomMipSize(atlas_size, mip);
    vec2 local = screen_texel * (1.0 / float(1 << mip)) - 0.5;
    vec2 coord = clamp(
        vec2(origin) + local + 0.5,
        vec2(origin) + 0.5,
        vec2(origin + size) - 0.5) * u_view_pixel_size;
    return textureLod(colortex12, coord, 0.0).rgb;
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
