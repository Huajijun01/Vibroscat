#ifndef LIB_CLOUD_COMMON_AIR_FADE_GLSL
#define LIB_CLOUD_COMMON_AIR_FADE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// Log2 correction to the ratio of sky scattering behind the layer to scattering in front.
// Iris precomputes the solar elevation and camera altitude coefficients for both crossings.
vec3 CloudAirFromBelow(vec3 view_dir, out vec3 height_term) {
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float horizon = 1.0 / (1.0 + 12.405 * max(view_dir.y, 0.0));
    float light_lobe = 1.0 / (1.0 + 6.7268 * (1.0 - u_cloud_air_lobes.x * sun_cos));
    float curvature = horizon * (1.0 - horizon);
    height_term = u_cloud_air_height + horizon * u_cloud_air_horizon_height;
    vec3 correction = u_cloud_air_base + sun_cos * u_cloud_air_direction
        + horizon * (u_cloud_air_horizon + sun_cos * u_cloud_air_horizon_direction)
        + vec3(1.3194, 1.5122, 1.0114) * curvature
        - vec3(0.4712, 0.4469, 0.5333) * light_lobe;
    if (u_cloud_air_lobes.y > 0.0) {
        float sunset_lobe = u_cloud_air_lobes.y / (1.0 + 2.9423 * (1.0 - sun_cos));
        float twilight_cos = u_cloud_air_lobes.y * sun_cos;
        height_term += vec3(1.3824, 1.9033, 1.2068) * (horizon * twilight_cos);
        correction += vec3(1.3956, 2.8578, 3.2230) * (curvature * twilight_cos)
            + vec3(2.9164, 2.7722, 2.2873) * sunset_lobe;
    }
    return correction;
}

// The fitted arc offsets account for light and view elevation along the chord.
vec3 CloudAirFromAbove(vec3 view_dir, float camera_altitude_km, float layer_km, float entry_km) {
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float arc = entry_km / ATM_PLANET_R;
    float sun_y = u_world_sun_dir.y + 1.2993 * arc * sun_cos;
    float grazing = saturate(6.6465 * (0.11427 + view_dir.y + 1.3232 * arc));
    float altitude = saturate((camera_altitude_km - 3.3133) * 0.02794);
    float height = (layer_km - 2.4) / 4.6;
    float forward_lobe = 0.5 + 0.5 * sun_cos;
    float low_sun = 1.0 / (1.0 + Pow2(6.0753 * max(sun_y, 0.0) + 1.1479 * min(sun_y, 0.0)));
    float twilight = saturate(4.9887 * (sun_y + 0.22061)) * saturate(8.7132 * (0.10345 - sun_y));
    float dusk = saturate(22.27 * (-sun_y - 0.00048)) * saturate(19.485 * (sun_y + 0.12315));
    return vec3(0.0537, 0.1660, 0.4434)
        + (vec3(0.6825, 0.3515, -0.1438) + vec3(0.3891, 0.3463, 0.2172) * height) * altitude
        + (vec3(0.9346, 0.7925, 0.7213) + vec3(0.3086, 0.2661, 0.2384) * height) * view_dir.y
        + vec3(0.5526, 0.2690, 0.0145) * forward_lobe
        - vec3(0.4553, 0.5065, 0.6495) * grazing
        - vec3(0.8518, 1.0874, 1.6226) * low_sun
        - vec3(0.4171, 0.3919, 0.2252) * (low_sun * sun_cos)
        + vec3(0.8398, 1.3380, 2.1139) * (low_sun * grazing)
        + vec3(-1.7278, -0.8263, 0.2001) * twilight
        - vec3(0.9494, 1.7561, 2.4408) * (twilight * altitude)
        - vec3(0.3206, 1.0208, 1.3031) * (twilight * grazing)
        + vec3(6.5908, 4.4494, 1.7561) * (twilight * grazing * forward_lobe)
        + vec3(2.2381, 2.0127, 1.4768) * (dusk * forward_lobe)
        + vec3(-1.7629, -1.0181, 0.0523) * (dusk * altitude);
}

vec3 CloudAirExtinctionFromAbove(float camera_altitude_km, float layer_km, float entry_km) {
    float drop_km = camera_altitude_km - layer_km;
    float sag_km = Pow2(entry_km) / (2.0 * ATM_PLANET_R);
    float gas = exp2(-0.19236 * layer_km) * (1.0 + 0.02935 * drop_km)
        / (1.0 + drop_km * (0.09664 + 0.004148 * drop_km - 0.003859 * sag_km));
    float ozone_span = 40.0 - 0.807 * layer_km;
    float ozone = (min(22.0, camera_altitude_km) + layer_km - 1.2) * ozone_span / max(drop_km, ozone_span);
    float aerosol = Pow2(max(2.36 - layer_km, 0.0)) / (1.0 + 3.495 * drop_km - sag_km);
    return vec3(0.018707, 0.027364, 0.051128) * gas
        + vec3(0.0000584, 0.0000429, 0.0000035) * ozone
        + vec3(0.04067, 0.04637, 0.05694) * aerosol;
}

// Piecewise fit to four-band transport. The two shell heights are equal for a thin sheet.
void FitCloudAir(
        vec3 view_dir,
        float entry_km,
        float bottom_km,
        float top_km,
        vec3 below_correction,
        vec3 height_term,
        out vec3 air_transmittance,
        out vec3 sky_fraction) {
    float camera_altitude_km = max(AtmosphereCameraAltitudeKm(), 0.0);
    vec3 extinction_log2;
    vec3 correction;
    if (AtmosphereCameraRadiusKm() > ATM_PLANET_R + top_km) {
        extinction_log2 = CloudAirExtinctionFromAbove(camera_altitude_km, top_km, entry_km);
        correction = CloudAirFromAbove(view_dir, camera_altitude_km, top_km, entry_km);
    } else {
        float distance_squared = Pow2(entry_km * 0.01);
        if (bottom_km == top_km) {
            extinction_log2 = u_cloud_air_cirrus.rgb
                + vec3(0.001077, 0.001403, 0.001536) * (distance_squared * u_cloud_air_cirrus.w);
        } else {
            extinction_log2 = vec3(0.109034, 0.130458, 0.176947)
                - vec3(0.022184, 0.025876, 0.032601) * camera_altitude_km
                - vec3(0.023214, 0.027003, 0.034032) * bottom_km
                + vec3(0.003603, 0.005165, 0.005551) * distance_squared;
        }
        correction = below_correction + height_term * ((bottom_km - 1.4) / 5.6);
    }

    air_transmittance = exp2(-entry_km * extinction_log2);
    vec3 front = (1.0 + 8.3628 * max(view_dir.y, 0.0)) * (1.0 - air_transmittance);
    sky_fraction = front / (front + air_transmittance * exp2(correction));
}

#endif // LIB_CLOUD_COMMON_AIR_FADE_GLSL
