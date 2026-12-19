#ifndef LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
#define LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/cirrus/cirrus.glsl"
#include "/lib/cloud/common/air_fade.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"

// The screen pass and the skybox bake share this entry. background_sky is the
// clear sky before any layer; transmittance is the product of layer values.
vec3 ComposeCloudLayers(vec3 background_sky, vec3 view_dir, vec3 volumetric_signal, float volumetric_entry_km, out float transmittance) {
#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    bool volume_first = AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM;
    bool has_volume = volume_first ? volumetric_signal.z < 254.0 / 255.0 : volumetric_signal != vec3(0.0, 0.0, 1.0);
    bool trace_cirrus = !volume_first || volumetric_signal.z > 1.0 / 255.0;
#elif defined(VOLUMETRIC_CLOUDS)
    bool has_volume = volumetric_signal != vec3(0.0, 0.0, 1.0);
#elif defined(CIRRUS)
    const bool has_volume = false;
    const bool trace_cirrus = true;
#endif // defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)

    float volumetric_transmittance = has_volume ? volumetric_signal.z : 1.0;
    float cirrus_transmittance = 1.0;
#if defined(CIRRUS)
    vec3 cirrus_radiance;
    float cirrus_entry_km;
    if (trace_cirrus) {
        RenderCirrusLayer(view_dir, background_sky, cirrus_radiance, cirrus_transmittance, cirrus_entry_km);
    }
    bool has_cirrus = cirrus_transmittance < 1.0;
#else
    const bool has_cirrus = false;
#endif // defined(CIRRUS)
    transmittance = volumetric_transmittance * cirrus_transmittance;
    if (!has_volume && !has_cirrus) return background_sky;

    float camera_radius_km = AtmosphereCameraRadiusKm();
    vec3 below_correction = vec3(0.0);
    vec3 height_term = vec3(0.0);
    bool below_layer = camera_radius_km <= ATM_PLANET_R + CLOUD_BASE_ALTITUDE
        || (has_cirrus && camera_radius_km <= CIRRUS_RADIUS_KM);
    if (below_layer) {
        below_correction = CloudAirFromBelow(view_dir, AtmosphereCameraAltitudeKm(), height_term);
    }

#if defined(VOLUMETRIC_CLOUDS)
    vec3 volumetric_fraction = vec3(0.0);
    vec3 volumetric_layer = vec3(0.0);
    if (has_volume) {
        vec3 air_transmittance = vec3(1.0);
        if (volumetric_entry_km > 0.0) {
            FitCloudAir(
                view_dir,
                volumetric_entry_km,
                CLOUD_BASE_ALTITUDE,
                CLOUD_TOP_ALTITUDE,
                below_correction,
                height_term,
                air_transmittance,
                volumetric_fraction);
        }
        vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
        volumetric_layer = air_transmittance * RelightClouds(volumetric_signal.xy, entry_position_km);
    }
#endif // defined(VOLUMETRIC_CLOUDS)

#if defined(CIRRUS)
    vec3 cirrus_fraction = vec3(0.0);
    vec3 cirrus_layer = vec3(0.0);
    if (has_cirrus) {
        vec3 air_transmittance;
        FitCloudAir(
            view_dir,
            cirrus_entry_km,
            CIRRUS_HEIGHT_KM,
            CIRRUS_HEIGHT_KM,
            below_correction,
            height_term,
            air_transmittance,
            cirrus_fraction);
        cirrus_layer = air_transmittance * cirrus_radiance;
    }
#endif // defined(CIRRUS)

#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    // Cumulative scattering cannot decrease at the farther crossing.
    vec3 far_fraction = max(volumetric_fraction, cirrus_fraction);
    vec3 near_fraction = volume_first ? volumetric_fraction : cirrus_fraction;
    float near_transmittance = volume_first ? volumetric_transmittance : cirrus_transmittance;
    vec3 sky_weight = (1.0 - near_transmittance) * near_fraction + (near_transmittance - transmittance) * far_fraction;
    vec3 cloud_radiance = volume_first
        ? volumetric_layer + volumetric_transmittance * cirrus_layer
        : cirrus_layer + cirrus_transmittance * volumetric_layer;
#elif defined(VOLUMETRIC_CLOUDS)
    vec3 sky_weight = (1.0 - transmittance) * volumetric_fraction;
    vec3 cloud_radiance = volumetric_layer;
#elif defined(CIRRUS)
    vec3 sky_weight = (1.0 - transmittance) * cirrus_fraction;
    vec3 cloud_radiance = cirrus_layer;
#endif // defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    return cloud_radiance + (sky_weight + transmittance) * background_sky;
}

#endif // LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
