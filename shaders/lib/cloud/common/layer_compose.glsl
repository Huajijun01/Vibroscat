#ifndef LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
#define LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/cirrus/cirrus.glsl"
#include "/lib/cloud/common/air_fade.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"

vec3 ComposeFadedLayer(vec3 layer_radiance, float layer_transmittance, vec3 air_transmittance, vec3 sky_fraction, vec3 background_sky) {
    return air_transmittance * layer_radiance + sky_fraction * ((1.0 - layer_transmittance) * background_sky);
}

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

    float camera_altitude_km = AtmosphereCameraAltitudeKm();
    float fit_weight = CloudAirFitWeight(camera_altitude_km);
    float camera_axis_km = AtmosphereCameraRadiusKm() * view_dir.y;
    float camera_tail;
    float horizon;
    float twilight_horizon;
    vec3 log_correction;
    if (fit_weight > 0.0) {
        log_correction = CloudAirLogCorrection(view_dir, horizon, twilight_horizon);
    }
    if (fit_weight < 1.0) {
        camera_tail = ChapmanTail(camera_axis_km, camera_altitude_km);
    }

    vec3 volumetric_fraction = vec3(0.0);
    vec3 volumetric_layer = vec3(0.0);
#if defined(VOLUMETRIC_CLOUDS)
    if (has_volume) {
        vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
        vec3 air_transmittance = vec3(0.0);
        if (fit_weight > 0.0) {
            FitVolumetricAir(camera_altitude_km, volumetric_entry_km, view_dir.y, log_correction, air_transmittance, volumetric_fraction);
        }
        if (fit_weight < 1.0) {
            vec3 chapman = ChapmanCloudTransmittance(
                camera_axis_km,
                camera_altitude_km,
                camera_tail,
                volumetric_entry_km,
                length(entry_position_km) - ATM_PLANET_R);
            air_transmittance = mix(chapman, air_transmittance, fit_weight);
            volumetric_fraction = mix(1.0 - chapman, volumetric_fraction, fit_weight);
        }
        vec3 scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
        volumetric_layer = ComposeFadedLayer(scattering, volumetric_signal.z, air_transmittance, volumetric_fraction, background_sky);
    }
#endif // defined(VOLUMETRIC_CLOUDS)

#if defined(CIRRUS)
    vec3 cirrus_layer = vec3(0.0);
    if (has_cirrus) {
        vec3 air_transmittance = vec3(0.0);
        vec3 cirrus_fraction = vec3(0.0);
        if (fit_weight > 0.0) {
            FitCirrusAir(
                camera_altitude_km,
                cirrus_entry_km,
                view_dir.y,
                log_correction,
                horizon,
                twilight_horizon,
                air_transmittance,
                cirrus_fraction);
        }
        if (fit_weight < 1.0) {
            vec3 chapman = ChapmanCloudTransmittance(
                camera_axis_km,
                camera_altitude_km,
                camera_tail,
                cirrus_entry_km,
                CIRRUS_HEIGHT_KM);
            air_transmittance = mix(chapman, air_transmittance, fit_weight);
            cirrus_fraction = mix(1.0 - chapman, cirrus_fraction, fit_weight);
        }
#if defined(VOLUMETRIC_CLOUDS)
        if (fit_weight > 0.0) {
            // Cumulative scattering cannot decrease between the two crossings.
            cirrus_fraction = max(cirrus_fraction, volumetric_fraction);
        }
#endif // defined(VOLUMETRIC_CLOUDS)
        cirrus_layer = ComposeFadedLayer(cirrus_radiance, cirrus_transmittance, air_transmittance, cirrus_fraction, background_sky);
    }
#endif // defined(CIRRUS)

#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    vec3 cloud_radiance = volume_first
        ? volumetric_layer + volumetric_transmittance * cirrus_layer
        : cirrus_layer + cirrus_transmittance * volumetric_layer;
#elif defined(VOLUMETRIC_CLOUDS)
    vec3 cloud_radiance = volumetric_layer;
#elif defined(CIRRUS)
    vec3 cloud_radiance = cirrus_layer;
#endif // defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    return cloud_radiance + transmittance * background_sky;
}

#endif // LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
