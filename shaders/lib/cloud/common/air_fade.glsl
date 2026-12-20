#ifndef LIB_CLOUD_COMMON_AIR_FADE_GLSL
#define LIB_CLOUD_COMMON_AIR_FADE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

#if defined(VOLUMETRIC_CLOUDS)
vec3 CloudAirExtinctionFromAbove(float camera_altitude_km, float layer_km, float entry_km) {
    float drop_km = camera_altitude_km - layer_km;
    float sag_km = Pow2(entry_km) / (2.0 * ATM_PLANET_R);
    float gas = exp2(-0.19236 * layer_km) * (1.0 + 0.02935 * drop_km)
        / (1.0 + drop_km * (0.09664 + 0.004148 * drop_km - 0.003859 * sag_km));
    float ozone_span = 40.0 - 0.807 * layer_km;
    float ozone = (min(22.0, camera_altitude_km) + layer_km - 1.2) * ozone_span / max(drop_km, ozone_span);
    float aerosol = Pow2(max(2.36 - layer_km, 0.0)) / (1.0 + 3.495 * drop_km - sag_km);
    return vec3(0.019071181, 0.027400836, 0.050404038) * gas
        + vec3(0.000057766, 0.000042841, 0.000004706) * ozone
        + vec3(0.040880375, 0.046382510, 0.056609561) * aerosol;
}

// Piecewise fit to four-band transport for the volumetric cloud shell.
void FitCloudAir(
        vec3 view_dir,
        float entry_km,
        float bottom_km,
        float top_km,
        out vec3 air_transmittance,
        out vec3 sky_fraction) {
    if (AtmosphereCameraRadiusKm() > ATM_PLANET_R + top_km) {
        vec3 extinction_log2 = CloudAirExtinctionFromAbove(AtmosphereCameraAltitudeKm(), top_km, entry_km);
        air_transmittance = exp2(-entry_km * extinction_log2);
        // Above the layer the lost air transmittance blends the background sky into the cloud.
        sky_fraction = vec3(1.0) - air_transmittance;
        return;
    }

    float yp = max(view_dir.y, 0.0);
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float horizon = 1.0 / (1.0 + 17.66 * yp);
    float sun_lobe = 1.0 / (1.0 + 60.0 * (1.0 - sun_cos));
    float moon_lobe = 1.0 / (1.0 + 60.0 * (1.0 + sun_cos));
    vec3 correction = u_cloud_air_coef_one
        + sun_cos * (u_cloud_air_coef_sc + sun_cos * u_cloud_air_coef_sc2)
        + u_cloud_air_coef_sl * sun_lobe
        + u_cloud_air_coef_ml * moon_lobe
        + horizon * (u_cloud_air_coef_h + sun_cos * u_cloud_air_coef_hsc);
    vec3 extinction_log2 = u_cloud_air_ext_base
        + vec3(-0.022957643, -0.026550765, -0.033172462) * (bottom_km - 1.4)
        + vec3(1.0445443e-07, 3.8957431e-07, -1.0845103e-07) * (entry_km * entry_km);
    air_transmittance = exp2(-entry_km * extinction_log2);
    vec3 front = (1.0 + 8.05 * yp) * (1.0 - air_transmittance);
    sky_fraction = front / (front + air_transmittance * exp2(correction));
}
#endif // defined(VOLUMETRIC_CLOUDS)

#if defined(CIRRUS)
// Four-band air transmittance to the cirrus shell; frame coefficients are
// evaluated in shaders.properties from the current camera altitude.
vec3 CirrusAirTransmittance(float entry_km) {
    vec3 optical_depth = entry_km * (u_cirrus_air_coef0
        + entry_km * (u_cirrus_air_coef1
        + entry_km * (u_cirrus_air_coef2
        + entry_km * u_cirrus_air_coef3)));
    return exp2(-max(optical_depth, 0.0));
}
#endif // defined(CIRRUS)

#endif // LIB_CLOUD_COMMON_AIR_FADE_GLSL
