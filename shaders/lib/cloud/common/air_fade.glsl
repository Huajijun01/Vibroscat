#ifndef LIB_CLOUD_COMMON_AIR_FADE_GLSL
#define LIB_CLOUD_COMMON_AIR_FADE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// Log2 correction to the ratio of sky scattering behind the layer to scattering in front.
// Both crossings above the camera share the angular fit, affine in layer height.
vec3 CloudAirFromBelow(vec3 view_dir, out vec3 height_term) {
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float sun_lobe = 1.0 / (1.0 + 3.44 * (1.0 - sun_cos));
    float moon_lobe = 1.0 / (1.0 + 3.44 * (1.0 + sun_cos));
    float horizon = 1.0 / (1.0 + 17.66 * max(view_dir.y, 0.0));
    height_term = vec3(-1.2591, -1.1886, -1.0946) + u_cloud_air_height_horizon * horizon;
    vec3 horizon_term = u_cloud_air_below_horizon + vec3(1.0195, 0.6282, 0.4179) * sun_cos;
    return u_cloud_air_below_base
        + u_cloud_air_below_sun * sun_cos
        + u_cloud_air_below_sun_lobe * sun_lobe
        + u_cloud_air_below_moon_lobe * moon_lobe
        + horizon_term * horizon;
}

// Approximate the local solar elevation and grazing angle at the crossing to first order.
vec3 CloudAirFromAbove(vec3 view_dir, float camera_altitude_km, float layer_km, float entry_km) {
    float sun_cos = dot(view_dir, u_world_sun_dir);
    float arc = entry_km / ATM_PLANET_R;
    float sun_y = u_world_sun_dir.y + arc * sun_cos;
    float grazing = saturate(10.66 * (0.1 + view_dir.y + arc));
    float altitude = saturate((camera_altitude_km - 4.0) * 0.029);
    float forward_lobe = saturate((sun_cos + 0.5) * 0.722);
    float low_sun = 1.0 / (1.0 + Pow2(9.64 * max(sun_y, 0.0) + 2.845 * min(sun_y, 0.0)));
    float twilight = saturate(10.93 * (sun_y + 0.149)) * saturate(15.0 * (0.0584 - sun_y));
    float dusk = saturate(26.0 * (-sun_y - 0.012)) * saturate(19.0 * (sun_y + 0.148));
    return vec3(0.0051, 0.0003, -0.1034)
        + vec3(0.8872, 0.5128, 0.1197) * altitude
        + vec3(0.0658, 0.0974, 0.0693) * ((layer_km - 2.4) / 4.6)
        - vec3(1.4011, 1.0586, 0.9586) * max(-view_dir.y - 0.25, 0.0)
        - vec3(1.1407, 1.5518, 1.7171) * low_sun
        + vec3(-0.6872, 0.2455, 0.9924) * twilight
        - vec3(1.3069, 1.9988, 1.6400) * (twilight * altitude)
        + vec3(2.8900, 1.5473, 0.2244) * (twilight * grazing * forward_lobe)
        - vec3(0.2220, 0.1862, 0.0034) * grazing
        + vec3(1.4212, 1.6257, 1.8741) * (low_sun * grazing)
        - vec3(0.5927, 0.9635, 1.4021) * (twilight * grazing)
        + vec3(0.2307, -0.0637, -0.3623) * (low_sun * sun_cos)
        + vec3(-0.1537, 0.5885, 1.1276) * (twilight * forward_lobe)
        - vec3(0.3861, 0.4427, 0.9133) * (altitude * low_sun)
        + vec3(0.3175, 0.4205, 0.5101) * (low_sun * grazing * sun_cos)
        + vec3(2.9690, 1.1303, 0.1163) * (dusk * grazing * forward_lobe);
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
    vec3 extinction_log2;
    vec3 correction;
    if (AtmosphereCameraRadiusKm() > ATM_PLANET_R + top_km) {
        float camera_altitude_km = max(AtmosphereCameraAltitudeKm(), 0.0);
        extinction_log2 = CloudAirExtinctionFromAbove(camera_altitude_km, top_km, entry_km);
        correction = CloudAirFromAbove(view_dir, camera_altitude_km, top_km, entry_km);
    } else {
        float distance_squared = Pow2(entry_km * 0.01);
        if (bottom_km == top_km) {
            extinction_log2 = u_cloud_air_cirrus.rgb
                + vec3(0.001077, 0.001403, 0.001536) * (distance_squared * u_cloud_air_cirrus.a);
        } else {
            extinction_log2 = vec3(0.109034, 0.130458, 0.176947)
                + u_cloud_air_shell_altitude
                - vec3(0.023214, 0.027003, 0.034032) * bottom_km
                + vec3(0.003603, 0.005165, 0.005551) * distance_squared;
        }
        correction = below_correction + height_term * ((bottom_km - 1.4) / 5.6);
    }

    vec3 extinction_distance = -entry_km * extinction_log2;
    air_transmittance = exp2(extinction_distance);
    vec3 front = (1.0 + 8.05 * max(view_dir.y, 0.0)) * (1.0 - air_transmittance);
    sky_fraction = front / (front + exp2(extinction_distance + correction));
}

#endif // LIB_CLOUD_COMMON_AIR_FADE_GLSL
