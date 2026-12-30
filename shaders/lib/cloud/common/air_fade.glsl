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
    float gas = exp2(-0.167911604 * layer_km) * (1.0 + 0.0249009518 * drop_km)
        / (1.0 + drop_km * (0.0777554602 + 0.00355861801 * drop_km - 0.00307176045 * sag_km));
    float ozone_span = 44.7376934 - 2.26518893 * layer_km;
    float ozone = (min(25.6934857, camera_altitude_km) + layer_km - 2.7) * ozone_span / max(drop_km, ozone_span);
    float aerosol = Pow2(max(2.04995765 - layer_km, 0.0)) / (1.0 + 4.2065548 * drop_km - sag_km);
    return vec3(0.0195531843, 0.0269769258, 0.0497914301) * gas
        + vec3(0.0000442487434, 0.0000386649342, 0.0) * ozone
        + vec3(0.118273005, 0.129933495, 0.15825997) * aerosol;
}

// Piecewise fit to four-band transport for the volumetric cloud shell.
void FitCloudAir(
        vec3 view_dir,
        float entry_km,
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

    // The cloud base is a shader option, so these coefficients are constant per variant.
    const float base_offset = CLOUD_BASE_ALTITUDE - 1.4;
    const vec3 lobe_bias = vec3(1.0)
        + base_offset * (vec3(-0.495045393, -0.354261825, 0.244067518)
        + base_offset * vec3(0.514039787, 0.34111009, 0.107502172));
    float yp = max(view_dir.y, 0.0);
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float horizon = 1.0 / (lobe_bias.z + 20.7872827 * yp);
    float sun_lobe = 1.0 / (lobe_bias.x + 11.8211522 * (1.0 - sun_cos));
    float moon_lobe = 1.0 / (lobe_bias.y + 6.45153058 * (1.0 + sun_cos));
    vec3 correction = u_cloud_air_coef_one
        + sun_cos * (u_cloud_air_coef_sc + sun_cos * u_cloud_air_coef_sc2)
        + u_cloud_air_coef_sl * sun_lobe
        + u_cloud_air_coef_ml * moon_lobe
        + horizon * (u_cloud_air_coef_h + sun_cos * u_cloud_air_coef_hsc);
    vec3 extinction_log2 = u_cloud_air_ext_base
        + base_offset * (vec3(-0.0194180605, -0.0223449351, -0.0287837492)
        + base_offset * (vec3(-0.010796799, -0.0123557707, -0.015505589)
        + base_offset * vec3(0.00526022845, 0.0060052748, 0.00755649345)))
        + (vec3(-0.000000224713208, -0.000000273522414, -0.000000407537175)
        + base_offset * vec3(0.000000448123449, 0.000000531639263, 0.000000572695135)) * (entry_km * entry_km);
    air_transmittance = exp2(-entry_km * extinction_log2);
    const vec2 front_scale = vec2(1.0, 22.5531446)
        + base_offset * (vec2(-0.0784836925, 5.03868396)
        + base_offset * (vec2(0.351156058, -0.777495919)
        + base_offset * vec2(-0.0695944703, -1.03676326)));
    vec3 front = (front_scale.x + front_scale.y * yp) * (1.0 - air_transmittance);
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
