#ifndef LIB_MATERIAL_TRANSLUCENT_SKYLIGHT_NOISE_GLSL
#define LIB_MATERIAL_TRANSLUCENT_SKYLIGHT_NOISE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/noise.glsl"

float TranslucentSkylightNoise(ivec2 pixel) {
#ifdef TAA
    int skylight_dither_frame = STBNFrame() + STBN_STREAM_1;
#else
    int skylight_dither_frame = STBN_STREAM_1;
#endif // TAA
    return SampleSTBN(pixel, skylight_dither_frame);
}

#endif // LIB_MATERIAL_TRANSLUCENT_SKYLIGHT_NOISE_GLSL
