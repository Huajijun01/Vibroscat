#ifndef LIB_ATMOSPHERE_END_SKY_GLSL
#define LIB_ATMOSPHERE_END_SKY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/celestial.glsl"

vec3 RenderEndSky(vec3 world_dir) {
    vec3 map_dir = (mat3(shadowModelView) * world_dir).zxy;
    return LogLuv32ToLinear(SampleStarMapFastBicubic(
        utex_end_sky, StarMapEquirectUV(map_dir))) * (END_RADIANCE_SCALE * END_SKY_INTENSITY);
}

#endif // LIB_ATMOSPHERE_END_SKY_GLSL
