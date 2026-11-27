#ifndef LIB_POST_BLOOM_COMBINE_GLSL
#define LIB_POST_BLOOM_COMBINE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/post/bloom.glsl"

// Four bilinear taps at the source texel corners form the radius-1 tent.
vec3 SampleBloomKawase(ivec2 atlas_size, vec2 uv, int mip) {
    ivec2 origin = GetBloomMipOrigin(atlas_size, mip);
    ivec2 size = GetBloomMipSize(atlas_size, mip);
    vec2 pixel_size = u_view_pixel_size;
    vec2 tile_min = (vec2(origin) + 0.5) * pixel_size;
    vec2 tile_max = (vec2(origin + size) - 0.5) * pixel_size;
    float mip_scale = float(1 << mip);
    vec2 center = vec2(origin) * pixel_size + uv * (1.0 / mip_scale);
    vec2 offset = pixel_size * (0.5 / mip_scale);

    vec3 samples = textureLod(colortex12, clamp(center + offset, tile_min, tile_max), 0.0).rgb
                 + textureLod(colortex12, clamp(center - offset, tile_min, tile_max), 0.0).rgb
                 + textureLod(colortex12, clamp(center + vec2(offset.x, -offset.y), tile_min, tile_max), 0.0).rgb
                 + textureLod(colortex12, clamp(center + vec2(-offset.x, offset.y), tile_min, tile_max), 0.0).rgb;
    return samples * 0.25;
}

// The local coordinate is in texel-center units, so the cubic B-spline is
// centered on the same screen position the mip's texel grid represents.
vec3 SampleBloomBspline(ivec2 atlas_size, vec2 uv, int mip) {
    ivec2 origin = GetBloomMipOrigin(atlas_size, mip);
    ivec2 size = GetBloomMipSize(atlas_size, mip);
    vec2 pixel_size = u_view_pixel_size;
    vec2 tile_min = (vec2(origin) + 0.5) * pixel_size;
    vec2 tile_max = (vec2(origin + size) - 0.5) * pixel_size;
    float mip_scale = float(1 << mip);
    vec2 local = uv * (vec2(atlas_size) / mip_scale) - 0.5;
    vec2 base = floor(local);
    vec2 f = local - base;
    vec2 f2 = f * f;
    vec2 f3 = f2 * f;
    vec2 w0 = (1.0 - 3.0 * f + 3.0 * f2 - f3) * (1.0 / 6.0);
    vec2 w1 = (4.0 - 6.0 * f2 + 3.0 * f3) * (1.0 / 6.0);
    vec2 w2 = (1.0 + 3.0 * f + 3.0 * f2 - 3.0 * f3) * (1.0 / 6.0);
    vec2 w3 = f3 * (1.0 / 6.0);

    // Folding each adjacent tap pair into one bilinear fetch keeps the exact
    // weights with four fetches. The basis sums to one, so no renormalization.
    vec2 pair0 = w0 + w1;
    vec2 pair1 = w2 + w3;
    vec2 texel0 = base - 1.0 + w1 / pair0;
    vec2 texel1 = base + 1.0 + w3 / pair1;

    vec2 base_uv = vec2(origin) * pixel_size;
    vec2 uv00 = clamp(base_uv + (vec2(texel0.x, texel0.y) + 0.5) * pixel_size, tile_min, tile_max);
    vec2 uv01 = clamp(base_uv + (vec2(texel0.x, texel1.y) + 0.5) * pixel_size, tile_min, tile_max);
    vec2 uv10 = clamp(base_uv + (vec2(texel1.x, texel0.y) + 0.5) * pixel_size, tile_min, tile_max);
    vec2 uv11 = clamp(base_uv + (vec2(texel1.x, texel1.y) + 0.5) * pixel_size, tile_min, tile_max);

    return textureLod(colortex12, uv00, 0.0).rgb * (pair0.x * pair0.y)
         + textureLod(colortex12, uv01, 0.0).rgb * (pair0.x * pair1.y)
         + textureLod(colortex12, uv10, 0.0).rgb * (pair1.x * pair0.y)
         + textureLod(colortex12, uv11, 0.0).rgb * (pair1.x * pair1.y);
}

#endif // LIB_POST_BLOOM_COMBINE_GLSL
