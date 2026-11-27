#ifndef LIB_POST_BLOOM_GAUSS_GLSL
#define LIB_POST_BLOOM_GAUSS_GLSL

#include "/lib/contract/uniforms.glsl"

// Clamping the fetch coordinate to the edge texel centers keeps the bilinear
// footprint inside the source tile.
vec3 LoadBloomGaussTap(ivec2 full_size, vec2 src_min, vec2 src_max, vec2 coord) {
    vec2 clamped = clamp(coord, src_min, src_max);
    vec3 value = textureLod(colortex12, clamped / vec2(full_size), 0.0).rgb;
    return max(value, vec3(0.0));
}

// One bilinear fetch carries the adjacent Gaussian taps t and t + 1: the pair
// weight is their sum and the fetch position is their weighted midpoint.
void BloomGaussPair(float t, float sigma2, out float offset, out float weight) {
    float g0 = exp(-0.5 * t * t / sigma2);
    float g1 = exp(-0.5 * (t + 1.0) * (t + 1.0) / sigma2);
    weight = g0 + g1;
    offset = t + g1 / weight;
}

#endif // LIB_POST_BLOOM_GAUSS_GLSL
