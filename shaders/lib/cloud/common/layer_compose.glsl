#ifndef LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
#define LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/common/air_fade.glsl"
#include "/lib/cloud/cirrus/cirrus.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"

vec3 ComposeFadedLayer(vec3 layer_radiance, float layer_transmittance, vec3 fade, vec3 background_sky) {
    return fade * layer_radiance + (1.0 - fade) * ((1.0 - layer_transmittance) * background_sky);
}

vec3 ComposeVolumetricLayer(
        vec3 background_sky,
        vec3 view_dir,
        vec3 signal,
        float entry_km,
        float camera_axis_km,
        float camera_altitude_km,
        float camera_tail,
        out float layer_transmittance) {
    vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * entry_km;
    float entry_r_km = length(entry_position_km);
    vec3 scattering = RelightClouds(signal.xy, entry_position_km);
#if defined(WORLD_OVERWORLD) && defined(VOLUMETRIC_CLOUDS)
    if (thunderStrength > 0.0) {
        float daylight = 1.0 - smoothstep(CLOUD_TWILIGHT_FADE_START, CLOUD_TWILIGHT_FADE_END, -u_world_sun_dir.y);
        float opacity = 1.0 - signal.z;
        float storm_weight = thunderStrength * daylight * (opacity * opacity);
        // Effective liquid-water absorption for the long cloud light path in scene Rec.2020.
        scattering *= vec3(1.0) - storm_weight * vec3(0.40, 0.08, 0.01);
    }
#endif // defined(WORLD_OVERWORLD) && defined(VOLUMETRIC_CLOUDS)
    vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km, camera_tail, entry_km, entry_r_km - ATM_PLANET_R);
    layer_transmittance = signal.z;
    return ComposeFadedLayer(scattering, layer_transmittance, fade, background_sky);
}

#if defined(CIRRUS)
bool ComposeCirrusLayer(
        vec3 background_sky,
        vec3 view_dir,
        float camera_axis_km,
        float camera_altitude_km,
        float camera_tail,
        out vec3 layer_radiance,
        out float layer_transmittance) {
    vec3 cirrus_radiance;
    float cirrus_transmittance;
    float cirrus_entry_km;
    RenderCirrusLayer(view_dir, background_sky, cirrus_radiance, cirrus_transmittance, cirrus_entry_km);
    if (cirrus_transmittance >= 1.0) return false;
    vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km, camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
    layer_radiance = ComposeFadedLayer(cirrus_radiance, cirrus_transmittance, fade, background_sky);
    layer_transmittance = cirrus_transmittance;
    return true;
}
#endif // defined(CIRRUS)

// The screen pass and the skybox bake share this entry. background_sky is the
// clear sky before any layer; transmittance is the product of layer values.
vec3 ComposeCloudLayers(vec3 background_sky, vec3 view_dir, vec3 volumetric_signal, float volumetric_entry_km, out float transmittance) {
    vec3 cloud_radiance = vec3(0.0);
    float cloud_transmittance = 1.0;

    float camera_altitude_km = AtmosphereCameraAltitudeKm();
    float camera_axis_km = AtmosphereCameraRadiusKm() * view_dir.y;
    float camera_tail = ChapmanTail(camera_axis_km, camera_altitude_km);

#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    float volumetric_transmittance = volumetric_signal.z;
    if (AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM) {
        if (volumetric_transmittance < 254.0 / 255.0) {
            float layer_transmittance;
            cloud_radiance = ComposeVolumetricLayer(background_sky, view_dir, volumetric_signal, volumetric_entry_km, camera_axis_km, camera_altitude_km, camera_tail, layer_transmittance);
            cloud_transmittance = layer_transmittance;
        }
        if (volumetric_transmittance > 1.0 / 255.0) {
            vec3 cirrus_layer;
            float cirrus_transmittance;
            if (ComposeCirrusLayer(background_sky, view_dir, camera_axis_km,
                    camera_altitude_km, camera_tail, cirrus_layer, cirrus_transmittance)) {
                cloud_radiance += cloud_transmittance * cirrus_layer;
                cloud_transmittance *= cirrus_transmittance;
            }
        }
    } else {
        vec3 cirrus_layer;
        float cirrus_transmittance;
        if (ComposeCirrusLayer(background_sky, view_dir, camera_axis_km,
                camera_altitude_km, camera_tail, cirrus_layer, cirrus_transmittance)) {
            cloud_radiance = cirrus_layer;
            cloud_transmittance = cirrus_transmittance;
        }
        float layer_transmittance;
        vec3 volumetric_layer = ComposeVolumetricLayer(background_sky, view_dir, volumetric_signal, volumetric_entry_km, camera_axis_km, camera_altitude_km, camera_tail, layer_transmittance);
        cloud_radiance += cloud_transmittance * volumetric_layer;
        cloud_transmittance *= layer_transmittance;
    }
#elif defined(VOLUMETRIC_CLOUDS)
    float layer_transmittance;
    cloud_radiance = ComposeVolumetricLayer(background_sky, view_dir, volumetric_signal, volumetric_entry_km, camera_axis_km, camera_altitude_km, camera_tail, layer_transmittance);
    cloud_transmittance = layer_transmittance;
#elif defined(CIRRUS)
    vec3 cirrus_layer;
    float cirrus_transmittance;
    if (ComposeCirrusLayer(background_sky, view_dir, camera_axis_km, camera_altitude_km, camera_tail, cirrus_layer, cirrus_transmittance)) {
        cloud_radiance = cirrus_layer;
        cloud_transmittance = cirrus_transmittance;
    }
#endif // defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)

    transmittance = cloud_transmittance;
    return cloud_radiance + cloud_transmittance * background_sky;
}

#endif // LIB_CLOUD_COMMON_LAYER_COMPOSE_GLSL
