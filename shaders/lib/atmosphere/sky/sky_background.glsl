#ifndef LIB_ATMOSPHERE_SKY_SKY_BACKGROUND_GLSL
#define LIB_ATMOSPHERE_SKY_SKY_BACKGROUND_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinate_transforms.glsl"
#if defined(WORLD_NETHER)
#include "/lib/atmosphere/sky/nether_environment.glsl"
#else
#include "/lib/atmosphere/lut/sky_view_lut.glsl"
#endif // defined(WORLD_NETHER)
#if defined(WORLD_END)
#include "/lib/atmosphere/sky/end_sky.glsl"
#elif defined(WORLD_OVERWORLD)
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/sky/celestial.glsl"
#include "/lib/atmosphere/lut/transmittance.glsl"
#include "/lib/color/color_conversion.glsl"
#endif // defined(WORLD_END)

// Visible background sky in linear RGB before dithering; the same direction legitimately
// yields different values for clear in-scatter, reflection and diffuse lighting reads.
vec3 SampleSkyBackground(vec3 direction_world) {
#if defined(WORLD_NETHER)
    return NetherFogRadiance();
#elif defined(WORLD_END)
    vec4 view_transmittance = EndViewTransmittance(direction_world);
    return max(SampleClearSkyInscatter(direction_world) + RenderEndStarMap(direction_world, view_transmittance), vec3(0.0));
#else
    vec3 sky_color = SampleClearSkyInscatter(direction_world);
    bool horizon_occluded = CameraHorizonOccluded(direction_world);
    if (!horizon_occluded) {
        float camera_radius_km = AtmosphereCameraRadiusKm();
        vec4 view_transmittance = SampleTransmittance(utex_tslut, camera_radius_km,
            AtmosphereCameraRadiusSquaredKm2(),
            dot(AtmosphereCameraPosition(), direction_world) / camera_radius_km);
        vec3 transmittance_rgb = TransmittanceToLinearRec2020(view_transmittance, vec4(1.0));
        if (u_star_night_fade > 0.0) {
            sky_color += RenderStarMap(direction_world) * transmittance_rgb * u_star_night_fade;
        }
        sky_color += RenderCelestialDiscs(direction_world) * transmittance_rgb;
    }
    return sky_color;
#endif // defined(WORLD_NETHER)
}

vec3 SampleSkyBackgroundAtPixel(ivec2 texel) {
#if defined(WORLD_NETHER)
    return NetherFogRadiance();
#else
    vec2 uv = (vec2(texel) + 0.5) * u_render_pixel_size;
    vec3 direction_world = WorldRayFromScreenUV(uv);
    return SampleSkyBackground(direction_world);
#endif // defined(WORLD_NETHER)
}

#endif // LIB_ATMOSPHERE_SKY_SKY_BACKGROUND_GLSL
