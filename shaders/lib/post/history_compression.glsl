#ifndef LIB_POST_HISTORY_COMPRESSION_GLSL
#define LIB_POST_HISTORY_COMPRESSION_GLSL

// History-space compression, not a display DRT; fitted to the GT7 gray response.
// FastTonemap and FastInvTonemap must keep identical constants to stay exact inverses.
vec3 FastTonemap(vec3 x) {
    return x / (0.951067 * x + 0.344568);
}

vec3 FastInvTonemap(vec3 y) {
    return 0.344568 * y / (1.0 - 0.951067 * y);
}

// TAA history round-trip; HDRDecompress is its exact inverse.
vec3 HDRCompress(vec3 x) {
    return sqrt(FastTonemap(x));
}

vec3 HDRDecompress(vec3 y) {
    return FastInvTonemap(y * y);
}

#endif // LIB_POST_HISTORY_COMPRESSION_GLSL
