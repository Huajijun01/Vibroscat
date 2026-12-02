#ifndef LIB_CLOUD_COMMON_COMPOSE_GLSL
#define LIB_CLOUD_COMMON_COMPOSE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/cloud/common/air_fade.glsl"
#include "/lib/cloud/cirrus/cirrus.glsl"
#include "/lib/cloud/volumetric/march/lighting.glsl"

// The screen pass and the skybox bake share this entry. background_sky is the
// clear sky before any layer; transmittance is the product of layer values.
vec3 ComposeCloudLayers(vec3 background_sky, vec3 view_dir, vec3 volumetric_signal,
    float volumetric_entry_km, out float transmittance
) {
    vec3 cloud_radiance = vec3(0.0);
    float cloud_transmittance = 1.0;

    float camera_altitude_km = AtmosphereCameraAltitudeKm();
    float camera_axis_km = AtmosphereCameraRadiusKm() * view_dir.y;
    float camera_tail = ChapmanTail(camera_axis_km, camera_altitude_km);

#if defined(VOLUMETRIC_CLOUDS) && defined(CIRRUS)
    float volumetric_transmittance = volumetric_signal.z;
    if (AtmosphereCameraRadiusKm() < CIRRUS_BOTTOM_RADIUS_KM) {
        if (volumetric_transmittance < 254.0 / 255.0) {
            vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
            float entry_r_km = length(entry_position_km);
            vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
            vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
            cloud_radiance = fade * volumetric_scattering
                + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
            cloud_transmittance = volumetric_transmittance;
        }
        if (volumetric_transmittance > 1.0 / 255.0) {
            vec3 cirrus_radiance;
            float cirrus_transmittance;
            float cirrus_entry_km;
            RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
                cirrus_transmittance, cirrus_entry_km);
            if (cirrus_transmittance < 1.0) {
                vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                    camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
                vec3 cirrus_scattering = fade * cirrus_radiance
                    + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
                cloud_radiance += cloud_transmittance * cirrus_scattering;
                cloud_transmittance *= cirrus_transmittance;
            }
        }
    } else {
        vec3 cirrus_radiance;
        float cirrus_transmittance;
        float cirrus_entry_km;
        RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
            cirrus_transmittance, cirrus_entry_km);
        if (cirrus_transmittance < 1.0) {
            vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
                camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
            cloud_radiance = fade * cirrus_radiance
                + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
            cloud_transmittance = cirrus_transmittance;
        }
        vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
        float entry_r_km = length(entry_position_km);
        vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
        vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
            camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
        vec3 volumetric_layer = fade * volumetric_scattering
            + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
        cloud_radiance += cloud_transmittance * volumetric_layer;
        cloud_transmittance *= volumetric_transmittance;
    }
#elif defined(VOLUMETRIC_CLOUDS)
    float volumetric_transmittance = volumetric_signal.z;
    vec3 entry_position_km = AtmosphereCameraPosition() + view_dir * volumetric_entry_km;
    float entry_r_km = length(entry_position_km);
    vec3 volumetric_scattering = RelightClouds(volumetric_signal.xy, entry_position_km);
    vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
        camera_tail, volumetric_entry_km, entry_r_km - ATM_PLANET_R);
    cloud_radiance = fade * volumetric_scattering
        + (1.0 - fade) * ((1.0 - volumetric_transmittance) * background_sky);
    cloud_transmittance = volumetric_transmittance;
#elif defined(CIRRUS)
    vec3 cirrus_radiance;
    float cirrus_transmittance;
    float cirrus_entry_km;
    RenderCirrusLayer(view_dir, background_sky, cirrus_radiance,
        cirrus_transmittance, cirrus_entry_km);
    if (cirrus_transmittance < 1.0) {
        vec3 fade = ChapmanCloudTransmittance(camera_axis_km, camera_altitude_km,
            camera_tail, cirrus_entry_km, CIRRUS_HEIGHT_KM);
        cloud_radiance = fade * cirrus_radiance
            + (1.0 - fade) * ((1.0 - cirrus_transmittance) * background_sky);
        cloud_transmittance = cirrus_transmittance;
    }
#endif

    transmittance = cloud_transmittance;
    return cloud_radiance + cloud_transmittance * background_sky;
}

#endif // LIB_CLOUD_COMMON_COMPOSE_GLSL
