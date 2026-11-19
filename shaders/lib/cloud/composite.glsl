#ifndef LIB_CLOUD_COMPOSITE_GLSL
#define LIB_CLOUD_COMPOSITE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/celestial.glsl"
#include "/lib/atmosphere/transmittance.glsl"
#include "/lib/cloud/cirrus.glsl"
#include "/lib/cloud/lighting.glsl"
#include "/lib/cloud/signal.glsl"

const float CLOUD_LAYER_OPAQUE_TRANSMITTANCE = 1.0e-4;
const float CLOUD_LAYER_NO_DISTANCE = 1.0e9;

struct CloudLayer {
    vec3 radiance;
    float transmittance;
    float distance_km;
};

CloudLayer EmptyCloudLayer() {
    return CloudLayer(vec3(0.0), 1.0, CLOUD_LAYER_NO_DISTANCE);
}

vec3 ApplyCloudLayer(CloudLayer layer, vec3 background) {
    return layer.radiance + layer.transmittance * background;
}

CloudLayer CloudLayerOver(CloudLayer near_layer, CloudLayer far_layer) {
    return CloudLayer(ApplyCloudLayer(near_layer, far_layer.radiance),
        near_layer.transmittance * far_layer.transmittance,
        min(near_layer.distance_km, far_layer.distance_km));
}

// The affine layer keeps true T while fading its sky composite toward clear sky K.
CloudLayer FadeCloudLayer(vec3 scattering, float transmittance, vec3 fade,
    vec3 clear_sky, float distance_km
) {
    vec3 radiance = fade * scattering + (1.0 - fade) * (1.0 - transmittance) * clear_sky;
    return CloudLayer(radiance, transmittance, distance_km);
}

void BuildCloudLayers(vec3 view_dir, vec3 sky_color, CloudSignal volumetric_signal,
    vec3 volumetric_surface_pos, float volumetric_distance_km, float cirrus_end_km,
    out CloudLayer volumetric_layer, out CloudLayer cirrus_layer,
    inout vec4 view_transmittance, inout bool view_transmittance_cached
) {
    volumetric_layer = EmptyCloudLayer();
    cirrus_layer = EmptyCloudLayer();
    bool volumetric_hit = volumetric_signal.transmittance < 0.99999;
    float volumetric_transmittance = volumetric_hit ? volumetric_signal.transmittance : 1.0;
    CirrusLayerSample cirrus = CirrusLayerSample(vec3(0.0), 1.0, vec3(0.0), CLOUD_LAYER_NO_DISTANCE);
#ifdef CIRRUS
    bool cirrus_occluded = volumetric_transmittance <= CLOUD_LAYER_OPAQUE_TRANSMITTANCE
        && AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM
        && ATM_PLANET_R + CLOUD_TOP_ALTITUDE < CIRRUS_BOTTOM_RADIUS_KM;
    if (!cirrus_occluded) cirrus = RenderCirrusLayer(view_dir, sky_color, cirrus_end_km);
#endif
    bool cirrus_hit = cirrus.transmittance < 1.0;
    if (!volumetric_hit && !cirrus_hit) return;

    float volumetric_surface_r = 0.0;
    vec3 volumetric_scattering = vec3(0.0);
    if (volumetric_hit) {
        volumetric_surface_r = length(volumetric_surface_pos);
        volumetric_scattering = RelightClouds(volumetric_signal,
            volumetric_surface_pos, volumetric_surface_r, sky_color);
    }

#if defined(CLOUD_MILKYWAY_GLOW) || defined(CIRRUS_MILKYWAY_GLOW)
#if defined(CLOUD_MILKYWAY_GLOW) && defined(CIRRUS_MILKYWAY_GLOW)
    bool milkyway_scattered = volumetric_hit || cirrus_hit;
#elif defined(CLOUD_MILKYWAY_GLOW)
    bool milkyway_scattered = volumetric_hit;
#else
    bool milkyway_scattered = cirrus_hit;
#endif
    if (u_star_night_fade > 0.0 && milkyway_scattered) {
        vec3 milkyway_glow = RenderMilkyWayGlow(view_dir, vec4(1.0), CelestialContextFor(view_dir));
#ifdef CLOUD_MILKYWAY_GLOW
        volumetric_scattering += milkyway_glow
            * (volumetric_signal.scattering.y * CLOUD_MILKYWAY_TRANSMISSION);
#endif
#ifdef CIRRUS_MILKYWAY_GLOW
        cirrus.radiance += milkyway_glow * ((1.0 - cirrus.transmittance) * CIRRUS_MILKYWAY_TRANSMISSION);
#endif
    }
#endif

    bool ground_hit = PlanetHorizonOccluded(AtmosphereCameraPosition(),
        AtmosphereCameraRadiusSquaredKm2(), view_dir, ATM_PLANET_R2);
    vec4 camera_transmittance = view_transmittance;
    if (ground_hit || !view_transmittance_cached) {
        camera_transmittance = SampleTransmittance(utex_tslut,
            AtmosphereCameraRadiusKm(), AtmosphereCameraRadiusSquaredKm2(),
            ground_hit ? -view_dir.y : view_dir.y);
    }
    view_transmittance = camera_transmittance;
    view_transmittance_cached = !ground_hit;

    if (volumetric_hit) {
        vec3 fade = AtmosphereTransmittanceToSurface(volumetric_surface_pos,
            view_dir, volumetric_surface_r, ground_hit, camera_transmittance);
        volumetric_layer = FadeCloudLayer(volumetric_scattering, volumetric_transmittance,
            fade, sky_color, volumetric_distance_km);
    }
    if (cirrus_hit) {
        vec3 fade = AtmosphereTransmittanceToSurface(cirrus.surface_pos_km,
            view_dir, length(cirrus.surface_pos_km), ground_hit, camera_transmittance);
        cirrus_layer = FadeCloudLayer(cirrus.radiance, cirrus.transmittance, fade, sky_color, cirrus.entry_km);
    }
}

vec3 RenderCloudLayers(vec3 view_dir, vec3 sky_color, CloudSignal volumetric_signal,
    vec3 volumetric_surface_pos, float volumetric_entry_km, out vec3 cloud_transmittance,
    inout vec4 view_transmittance, inout bool view_transmittance_cached
) {
    CloudLayer volumetric_layer;
    CloudLayer cirrus_layer;
    float volumetric_distance_km = length(volumetric_surface_pos - AtmosphereCameraPosition());
    BuildCloudLayers(view_dir, sky_color, volumetric_signal, volumetric_surface_pos, volumetric_distance_km,
        CLOUD_LAYER_NO_DISTANCE, volumetric_layer, cirrus_layer, view_transmittance, view_transmittance_cached);
    cloud_transmittance = vec3(volumetric_layer.transmittance * cirrus_layer.transmittance);
    CloudLayer combined = volumetric_layer.distance_km < cirrus_layer.distance_km
        ? CloudLayerOver(volumetric_layer, cirrus_layer) : CloudLayerOver(cirrus_layer, volumetric_layer);
    return ApplyCloudLayer(combined, sky_color);
}

#endif // LIB_CLOUD_COMPOSITE_GLSL
