#ifndef LIB_ATMOSPHERE_SKY_RADIANCE_GLSL
#define LIB_ATMOSPHERE_SKY_RADIANCE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/illumination.glsl"
#include "/lib/atmosphere/media.glsl"
#include "/lib/atmosphere/transmittance.glsl"
#include "/lib/scattering/phase.glsl"

const float ATM_NUM_STEPS = 32.0;

// The bake's light frame, not world-space lighting: the End key is the native shadow
// light pinned to the bake frame's +Z axis; the Overworld uses the host LUT frame.
vec3 AtmosphereBakeLightDir() {
#if defined(WORLD_END)
    return vec3(0.0, WorldLightDir().y,
        sqrt(max(1.0 - WorldLightDir().y * WorldLightDir().y, 0.0)));
#else
    return u_sky_lut_sun_dir;
#endif
}

float AtmosphereBakeCameraLightDot(vec3 camera_pos, vec3 bake_light_dir) {
#if defined(WORLD_END)
    return dot(camera_pos, bake_light_dir);
#else
    return u_cam_sun_dot;
#endif
}

// Uses this frame's pinned atmosphere camera and LUT-aligned sun direction.
vec4 ComputeSkyRadiance(vec3 view_dir) {
    vec3 camera_pos = AtmosphereCameraPosition();
    vec3 sun_dir = AtmosphereBakeLightDir();
    float cam_sun_dot = AtmosphereBakeCameraLightDot(camera_pos, sun_dir);
    float t0, t1;
    if (!RayIntersectSphere(camera_pos, view_dir, ATM_ATMO_R, t0, t1)) return vec4(0.0);

    // Horizon below-dip: below-horizon rays end ATM_HORIZON_DIP_SCALE km beneath the surface so the
    // march integrates denser low air (hazier horizon); the dip also disables the ground term below.
    // The End keeps the real ground sphere so its ground closure stays active.
    float max_dist = t1;
    bool ground_hit = false;
    {
        float ground_radius = ATM_PLANET_R;
#if defined(ATM_HORIZON_DIP) && defined(WORLD_OVERWORLD)
        ground_radius = max(ATM_PLANET_R - ATM_HORIZON_DIP_SCALE, 1.0);
#endif
        float t_entry;
        float t_discard;  // far root, unread
        if (RayIntersectSphere(camera_pos, view_dir, ground_radius, t_entry, t_discard) && t_entry > 0.0) {
            max_dist = t_entry;
            ground_hit = true;
        }
    }
    if (max_dist <= 0.0) return vec4(0.0);

    float cos_vs = dot(view_dir, sun_dir);
    // Precondition: the only caller passes AtmosphereCameraPosition() and the LUT sun direction.
    float phase_rayleigh   = PhaseRayleigh(cos_vs);
    float phase_mie   = AtmMiePhase(cos_vs);
#if defined(WORLD_OVERWORLD)
    float phase_mie_moon = AtmMiePhase(-cos_vs);  // moon=-sun, Rayleigh is even
#endif

    vec4  trans   = vec4(1.0);

    vec4 acc_ray = vec4(0.0);
    vec4 acc_mie = vec4(0.0);
    vec4 acc_x = vec4(0.0);
#if defined(WORLD_OVERWORLD)
    vec4 acc_ray_moon = vec4(0.0);
    vec4 acc_mie_moon = vec4(0.0);
#endif

    float t_prev = 0.0;

    for (float i = 1.0; i <= ATM_NUM_STEPS; i += 1.0) {
        float u = i / ATM_NUM_STEPS;
        float t_cur  = u * u * max_dist;
        float dt_seg = t_cur - t_prev;
        float t_mid  = (t_prev + t_cur) * 0.5;

        vec3 p_mid    = camera_pos + view_dir * t_mid;
        float r2_mid  = dot(p_mid, p_mid);
        float r_mid   = sqrt(r2_mid);

        // Only the transmittance LUT clamps to r >= planet radius (sqrt(r^2 - R^2) is undefined below
        // the surface); the media and the multiscatter LUT take the real signed radius.
        float r_lut   = max(r_mid, ATM_PLANET_R);
        float r2_lut  = r_lut * r_lut;

        AtmosphereMedia media = AtmosphereMediaAt(r_mid);

        float mu_mid = (cam_sun_dot + t_mid * cos_vs) / r_mid;
#if defined(WORLD_END)
        vec4 trans_mid = SampleTransmittance(utex_end_transmittance, r_lut, r2_lut, mu_mid);
        vec4 ms_mid = SampleMultiScatter(utex_end_mslut, r_mid, mu_mid);
#else
        // Fetch order deliberate: mslut between the tslut fetches (mirrored-mu driver note in cloud/composite.glsl).
        vec2 tslut_uv;
        vec2 tslut_uv_moon;
        GetTransmittanceLUTUVPair(r_lut, r2_lut, mu_mid, tslut_uv, tslut_uv_moon);
        // u > 1: planet-occluded light; clamp-to-edge would read the mu = -1 corner cell (SampleTransmittance contract).
        vec4 trans_mid = tslut_uv.x <= 1.0 ? textureLod(utex_tslut, tslut_uv, 0.0) : vec4(0.0);
        vec4 ms_mid = SampleMultiScatter(utex_mslut, r_mid, mu_mid);
        vec4 ts_moon_mid = tslut_uv_moon.x <= 1.0 ? textureLod(utex_tslut, tslut_uv_moon, 0.0) : vec4(0.0);
#endif

        vec4 rs_mid      = trans_mid * media.sigma_s_ray;
        vec4 ms_raw_mid  = trans_mid * media.sigma_s_mie;
        vec4 xs_mid      = media.sigma_s * ms_mid;
#if defined(WORLD_OVERWORLD)
        vec4 rs_moon_mid = ts_moon_mid * media.sigma_s_ray;
        vec4 ms_moon_mid = ts_moon_mid * media.sigma_s_mie;
#endif

        vec4 optical_depth_mid = media.sigma_t * dt_seg;
        vec4 step_trans = exp(-optical_depth_mid);
        vec4 integral  = (vec4(1.0) - step_trans) * (dt_seg / optical_depth_mid);

        vec4 w = trans * integral;
        acc_ray += w * rs_mid;
        acc_mie += w * ms_raw_mid;
        acc_x += w * xs_mid;
#if defined(WORLD_OVERWORLD)
        acc_ray_moon += w * rs_moon_mid;
        acc_mie_moon += w * ms_moon_mid;
#endif

        trans  *= step_trans;
        t_prev  = t_cur;
    }

    // Ground feedback approximating the bake: direct sun + ambient, albedo / PI; the MS LUT's isotropic
    // ambient stands in for the cosine-weighted field (radiance * PI = irradiance). Moon is direct-only.
#if defined(WORLD_END)
    // The End MS table is environment-illuminated absolute radiance; only single scattering
    // keys on the extracted remnant spectrum.
    vec4 radiance = ATM_SOLAR * (phase_rayleigh * acc_ray + phase_mie * acc_mie) + acc_x;
#else
    vec4 radiance = ATM_SOLAR   * (phase_rayleigh * acc_ray + phase_mie * acc_mie + acc_x)
         + ATM_MOON_IRR * (phase_rayleigh * acc_ray_moon + phase_mie_moon * acc_mie_moon);
#endif
#if !defined(ATM_HORIZON_DIP) || defined(WORLD_END)
    if (ground_hit) {
#if defined(WORLD_END)
        float ground_mu = (cam_sun_dot + max_dist * cos_vs) / ATM_PLANET_R;
        vec4 sun_trans = SampleTransmittance(utex_end_transmittance, ATM_PLANET_R, ATM_PLANET_R2, ground_mu);
        vec4 ground_irradiance = ATM_SOLAR * sun_trans * max(ground_mu, 0.0);
        vec4 ambient_radiance = SampleMultiScatter(utex_end_mslut, ATM_PLANET_R, ground_mu);
        radiance += trans * ((ATM_GROUND_ALBEDO / PI) * ground_irradiance + ATM_GROUND_ALBEDO * ambient_radiance);
#else
        float ground_mu = (u_cam_sun_dot + max_dist * cos_vs) / ATM_PLANET_R;
        vec4 sun_trans = SampleTransmittance(utex_tslut, ATM_PLANET_R, ATM_PLANET_R2, ground_mu);
        vec4 ground_irradiance = ATM_SOLAR * sun_trans * max(ground_mu, 0.0);
        vec4 ambient_radiance = ATM_SOLAR * SampleMultiScatter(utex_mslut, ATM_PLANET_R, ground_mu);
        vec4 moon_trans = SampleTransmittance(utex_tslut, ATM_PLANET_R, ATM_PLANET_R2, -ground_mu);
        ground_irradiance += ATM_MOON_IRR * moon_trans * max(-ground_mu, 0.0);
        radiance += trans * ((ATM_GROUND_ALBEDO / PI) * ground_irradiance + ATM_GROUND_ALBEDO * ambient_radiance);
#endif
    }
#endif
    return radiance;
}

#endif // LIB_ATMOSPHERE_SKY_RADIANCE_GLSL
