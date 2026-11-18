#ifndef LIB_ATMOSPHERE_END_SKY_GLSL
#define LIB_ATMOSPHERE_END_SKY_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/celestial.glsl"
#include "/lib/atmosphere/end_frame.glsl"
#include "/lib/atmosphere/end_atmosphere.glsl"
#include "/lib/atmosphere/illumination.glsl"
#include "/lib/atmosphere/spectral.glsl"

vec3 RenderEndSkyFrame(vec3 sky_dir, bool low_resolution) {
    float elevation = EndLightElevation();
    float c = cos(elevation);
    float s = sin(elevation);
    vec3 map_dir = vec3(c * sky_dir.x + s * sky_dir.y, -s * sky_dir.x + c * sky_dir.y, sky_dir.z);
    vec2 uv = StarMapEquirectUV(map_dir);
    vec3 background = LogLuv32ToLinear(low_resolution
        ? SampleStarMapLowresBspline(utex_end_sky_lowres, uv)
        : SampleStarMapFastBicubic(utex_end_sky, uv));
    vec3 transmitted = SpectralToLinearSRGBWhiteBalanced(
        ReconstructSpectrum(background) * EndViewTransmittance(sky_dir)) * ATM_EXPOSURE;
    vec3 sky = max(transmitted + EndSkyInscatter(sky_dir), vec3(0.0));
    return sky * (END_RADIANCE_SCALE * END_SKY_INTENSITY);
}

vec3 RenderEndSky(vec3 world_dir) {
    return RenderEndSkyFrame(WorldToEndSkyFrame(world_dir), false);
}

#endif // LIB_ATMOSPHERE_END_SKY_GLSL
