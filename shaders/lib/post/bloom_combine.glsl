#ifndef LIB_POST_BLOOM_COMBINE_GLSL
#define LIB_POST_BLOOM_COMBINE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/post/bloom.glsl"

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

    vec3 row0 = mix(textureLod(colortex12, uv0, 0.0).rgb,
                    textureLod(colortex12, vec2(uv1.x, uv0.y), 0.0).rgb, pair1.x);
    vec3 row1 = mix(textureLod(colortex12, vec2(uv0.x, uv1.y), 0.0).rgb,
                    textureLod(colortex12, uv1, 0.0).rgb, pair1.x);
    return mix(row0, row1, pair1.y);
}

#endif // LIB_POST_BLOOM_COMBINE_GLSL
