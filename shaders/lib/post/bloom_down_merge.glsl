#ifndef LIB_POST_BLOOM_DOWN_MERGE_GLSL
#define LIB_POST_BLOOM_DOWN_MERGE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/post/bloom.glsl"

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

#endif // LIB_POST_BLOOM_DOWN_MERGE_GLSL
