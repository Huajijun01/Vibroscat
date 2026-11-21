#ifndef LIB_CLOUD_COMPOSITE_GLSL
#define LIB_CLOUD_COMPOSITE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/chapman.glsl"
#include "/lib/cloud/cirrus.glsl"
#include "/lib/cloud/lighting.glsl"
#include "/lib/cloud/signal.glsl"

#if defined(CLOUD_LAYERS_ACTIVE)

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

void BuildCloudLayers(vec3 view_dir, vec3 sky_color,
#if defined(VOLUMETRIC_CLOUDS)
    CloudSignal volumetric_signal, vec3 volumetric_surface_pos, float volumetric_distance_km,
#endif
    float cirrus_end_km, out CloudLayer cirrus_layer
#if defined(VOLUMETRIC_CLOUDS)
    , out CloudLayer volumetric_layer
#endif
) {
    cirrus_layer = EmptyCloudLayer();
#if defined(VOLUMETRIC_CLOUDS)
    volumetric_layer = EmptyCloudLayer();
    bool volumetric_hit = volumetric_signal.transmittance < 0.99999;
    float volumetric_transmittance = volumetric_hit ? volumetric_signal.transmittance : 1.0;
#endif
#ifdef CIRRUS
    CirrusLayerSample cirrus = CirrusLayerSample(vec3(0.0), 1.0, vec3(0.0), CLOUD_LAYER_NO_DISTANCE);
    bool cirrus_occluded = false;
#if defined(VOLUMETRIC_CLOUDS)
    cirrus_occluded = volumetric_transmittance <= CLOUD_LAYER_OPAQUE_TRANSMITTANCE
        && AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM
        && ATM_PLANET_R + CLOUD_TOP_ALTITUDE < CIRRUS_BOTTOM_RADIUS_KM;
#endif
    if (!cirrus_occluded) cirrus = RenderCirrusLayer(view_dir, sky_color, cirrus_end_km);
    bool cirrus_hit = cirrus.transmittance < 1.0;
#endif
#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    if (!volumetric_hit && !cirrus_hit) return;
#elif defined(VOLUMETRIC_CLOUDS)
    if (!volumetric_hit) return;
#else
    if (!cirrus_hit) return;
#endif

    float camera_altitude_km = AtmosphereCameraAltitudeKm();
    float camera_axis = AtmosphereCameraRadiusKm() * view_dir.y;
    float camera_tail = ChapmanTail(camera_axis, camera_altitude_km);

#ifdef CIRRUS
    if (cirrus_hit) {
        vec3 fade = ChapmanCloudTransmittance(camera_axis, camera_altitude_km, camera_tail,
            cirrus.entry_km, CIRRUS_HEIGHT_KM);
        cirrus_layer = FadeCloudLayer(cirrus.radiance, cirrus.transmittance, fade, sky_color, cirrus.entry_km);
    }
#endif
#if defined(VOLUMETRIC_CLOUDS)
    if (volumetric_hit) {
        float volumetric_surface_r = length(volumetric_surface_pos);
        vec3 volumetric_scattering = RelightClouds(volumetric_signal,
            volumetric_surface_pos, volumetric_surface_r, sky_color);
        vec3 fade = ChapmanCloudTransmittance(camera_axis, camera_altitude_km, camera_tail,
            volumetric_distance_km, volumetric_surface_r - ATM_PLANET_R);
        volumetric_layer = FadeCloudLayer(volumetric_scattering, volumetric_transmittance,
            fade, sky_color, volumetric_distance_km);
    }
#endif
}

vec3 RenderCloudLayers(vec3 view_dir, vec3 sky_color,
#if defined(VOLUMETRIC_CLOUDS)
    CloudSignal volumetric_signal, vec3 volumetric_surface_pos,
#endif
    out vec3 cloud_transmittance
) {
    CloudLayer cirrus_layer;
#if defined(VOLUMETRIC_CLOUDS)
    CloudLayer volumetric_layer;
    float volumetric_distance_km = length(volumetric_surface_pos - AtmosphereCameraPosition());
    BuildCloudLayers(view_dir, sky_color, volumetric_signal, volumetric_surface_pos, volumetric_distance_km,
        CLOUD_LAYER_NO_DISTANCE, cirrus_layer, volumetric_layer);
    cloud_transmittance = vec3(volumetric_layer.transmittance * cirrus_layer.transmittance);
    CloudLayer combined = volumetric_layer.distance_km < cirrus_layer.distance_km
        ? CloudLayerOver(volumetric_layer, cirrus_layer) : CloudLayerOver(cirrus_layer, volumetric_layer);
#else
    BuildCloudLayers(view_dir, sky_color, CLOUD_LAYER_NO_DISTANCE, cirrus_layer);
    cloud_transmittance = vec3(cirrus_layer.transmittance);
    CloudLayer combined = cirrus_layer;
#endif
    return ApplyCloudLayer(combined, sky_color);
}

#endif // defined(CLOUD_LAYERS_ACTIVE)

#endif // LIB_CLOUD_COMPOSITE_GLSL
