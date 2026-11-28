#ifndef LIB_ATMOSPHERE_SKY_BACKGROUND_GLSL
#define LIB_ATMOSPHERE_SKY_BACKGROUND_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/coordinates.glsl"
#if defined(WORLD_NETHER)
#include "/lib/atmosphere/nether_medium.glsl"
#else
#include "/lib/atmosphere/sky_lut.glsl"
#endif
#if defined(WORLD_END)
#include "/lib/atmosphere/end_sky.glsl"
#elif defined(WORLD_OVERWORLD)
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/celestial.glsl"
#include "/lib/atmosphere/spectral.glsl"
#include "/lib/atmosphere/transmittance.glsl"
#endif

// Visible background sky in linear RGB before dithering; the same direction legitimately
// yields different values for clear in-scatter, reflection and diffuse lighting reads.
vec3 SampleSkyBackground(vec3 direction_world) {
#if defined(WORLD_NETHER)
    return NetherFogRadiance();
#elif defined(WORLD_END)
    vec4 view_transmittance = EndViewTransmittance(direction_world);
    return max(SampleClearSkyInscatter(direction_world)
        + RenderEndStarMap(direction_world, view_transmittance), vec3(0.0));
#else
    vec3 sky_color = SampleClearSkyInscatter(direction_world);
    bool horizon_occluded = PlanetHorizonOccluded(AtmosphereCameraPosition(),
        AtmosphereCameraRadiusSquaredKm2(), direction_world, ATM_PLANET_R2);
    if (!horizon_occluded) {
        float camera_radius_km = AtmosphereCameraRadiusKm();
        vec4 view_transmittance = SampleTransmittance(utex_tslut, camera_radius_km,
            AtmosphereCameraRadiusSquaredKm2(),
            dot(AtmosphereCameraPosition(), direction_world) / camera_radius_km);
        vec3 transmittance_rgb = TransmittanceToLinearRec2020(view_transmittance, vec4(1.0));
        if (u_star_night_fade > 0.0) {
            sky_color += RenderStarMap(direction_world) * transmittance_rgb
                * u_star_night_fade;
        }
        sky_color += RenderCelestialDiscs(direction_world) * transmittance_rgb;
    }
    return sky_color;
#endif
}

vec3 SampleSkyBackgroundAtPixel(ivec2 texel) {
#if defined(WORLD_NETHER)
    return NetherFogRadiance();
#else
    vec2 uv = (vec2(texel) + 0.5) * u_render_pixel_size;
    vec3 direction_world = WorldRayFromScreenUV(uv);
    return SampleSkyBackground(direction_world);
#endif
}

#endif // LIB_ATMOSPHERE_SKY_BACKGROUND_GLSL
