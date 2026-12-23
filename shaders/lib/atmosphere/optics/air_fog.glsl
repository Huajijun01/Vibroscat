#ifndef LIB_ATMOSPHERE_OPTICS_AIR_FOG_GLSL
#define LIB_ATMOSPHERE_OPTICS_AIR_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/ssbo/sky_light_data.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/optics/spectral_medium.glsl"
#include "/lib/atmosphere/light/sky_light.glsl"
#include "/lib/atmosphere/optics/phase.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(WORLD_END)
const vec3 AIRFOG_MIE_PHASE_G = END_DUST_PHASE_G;
const vec3 AIRFOG_MIE_PHASE_WEIGHT = END_DUST_PHASE_WEIGHT;
#else
const vec3 AIRFOG_MIE_PHASE_G = vec3(
    0.85,  // forward peak
    0.5,  // forward mid
    0.3); // backward
const vec3 AIRFOG_MIE_PHASE_WEIGHT = vec3(
    0.15,  // forward peak
    0.8,  // forward mid
    0.05); // backward
#endif // defined(WORLD_END)

#if defined(WORLD_END)
// End reference height in metres (60 m = 0.16 km reference medium altitude); density falls by 1/e per scale height.
const float AIRFOG_PROFILE_REFERENCE_HEIGHT_M = 60.0;
const float AIRFOG_PROFILE_SCALE_HEIGHT_M = 16.0;
#else
const float AIRFOG_PROFILE_REFERENCE_HEIGHT_M = AIR_FOG_REFERENCE_HEIGHT_M;
const float AIRFOG_PROFILE_SCALE_HEIGHT_M = AIR_FOG_SCALE_HEIGHT_M;
#endif // defined(WORLD_END)

const float AIR_FOG_MAX_HEIGHT_MULTIPLIER = 2.0;

// The epipolar step ceiling sits this many clear scale heights above max(reference, eye);
// its worst clear tail weight fraction is exp(-K) / (1 - exp(-K)).
const float AIR_FOG_EPIPOLAR_CEILING_SCALE_HEIGHTS = 8.0;
const float AIR_FOG_EPIPOLAR_CLEAR_TAIL_WEIGHT = 0.0003356;
const float AIR_FOG_EPIPOLAR_TAIL_TOLERANCE = 0.001;

struct AirFogDensityProfile {
    float clear_density;
    float rain_density;
    float eye_height_m;
};

struct AirFogMedium {
    vec3 extinction;
    vec3 scattering_ray;
    vec3 scattering_mie;
    float rain_mie;
};

AirFogDensityProfile AirFogProfile() {
#if defined(WORLD_END)
    return AirFogDensityProfile(1.0, 0.0, u_eye_height_m);
#else
    float dark_density = mix(AIR_FOG_DENSITY_NIGHT, AIR_FOG_DENSITY_DUSK, u_airfog_twilight_weight);
    float clear_density = mix(dark_density, AIR_FOG_DENSITY_DAY, u_airfog_day_weight);
    // Absolute camera altitude avoids cameraPosition's feet-player offset (Iris contract).
    return AirFogDensityProfile(clear_density, AIR_FOG_DENSITY_RAIN * saturate(u_rain_strength * u_rain_biome), u_eye_height_m);
#endif // defined(WORLD_END)
}

AirFogMedium AirFogReferenceMedium() {
#if defined(WORLD_END)
    AtmosphereMedia reference = AtmosphereMediaAt(ATM_PLANET_R + 0.1 + AIRFOG_PROFILE_REFERENCE_HEIGHT_M * 0.001);
#else
    AtmosphereMedia reference = AtmosphereMediaAt(ATM_PLANET_R + 0.2 + AIR_FOG_REFERENCE_HEIGHT_M * 0.001);
#endif // defined(WORLD_END)
    // Convert coefficients to RGB before Beer-Lambert, never exp(-tau): the radiance matrix is not multiplicative.
    vec3 white = SpectralToLinearAP1(vec4(1.0));
    // Coefficients sit far below 1, so the saturates only scrub signed-conversion artifacts.
    vec3 ray = saturate(SpectralToLinearAP1(reference.sigma_s_ray * 0.001) / white);
    vec3 mie = saturate(SpectralToLinearAP1(reference.sigma_s_mie * 0.001) / white);
    vec4 absorption_spectral = reference.sigma_t - reference.sigma_s_ray - reference.sigma_s_mie;
    vec3 absorption = saturate(SpectralToLinearAP1(absorption_spectral * 0.001) / white);
    return AirFogMedium(ray + mie + absorption, ray, mie, dot(reference.sigma_s_mie, vec4(0.25)) * 0.001);
}

// Profiles meet the reference height with matching value and slope; all exp arguments are nonpositive.
float AirFogHeightColumn(float lower_height_m, float upper_height_m, float length_m) {
    bool above_reference = lower_height_m >= AIRFOG_PROFILE_REFERENCE_HEIGHT_M;
    float lower_density_span = AIR_FOG_MAX_HEIGHT_MULTIPLIER - 1.0;
    float scale_height_m = above_reference ? AIRFOG_PROFILE_SCALE_HEIGHT_M : lower_density_span * AIRFOG_PROFILE_SCALE_HEIGHT_M;
    float x = (upper_height_m - lower_height_m) / scale_height_m;
    float height_integral = (1.0 - exp(-x)) / x;
    float mean_density;
    if (above_reference) {
        mean_density = exp((AIRFOG_PROFILE_REFERENCE_HEIGHT_M - lower_height_m) / scale_height_m) * height_integral;
    } else {
        mean_density = AIR_FOG_MAX_HEIGHT_MULTIPLIER - lower_density_span
            * exp((upper_height_m - AIRFOG_PROFILE_REFERENCE_HEIGHT_M) / scale_height_m) * height_integral;
    }
    return length_m * mean_density;
}

// Crossing rays split at the reference plane so the two halves stay additive.
float AirFogColumnDensity(AirFogDensityProfile profile, float direction_y, float length_m) {
    float height_delta = direction_y * length_m;
    float lower_height_m = profile.eye_height_m + min(height_delta, 0.0);
    float upper_height_m = profile.eye_height_m + max(height_delta, 0.0);
    float column;
    if (lower_height_m < AIRFOG_PROFILE_REFERENCE_HEIGHT_M && upper_height_m > AIRFOG_PROFILE_REFERENCE_HEIGHT_M) {
        float lower_length_m = length_m * (AIRFOG_PROFILE_REFERENCE_HEIGHT_M - lower_height_m) / (upper_height_m - lower_height_m);
        column = AirFogHeightColumn(lower_height_m, AIRFOG_PROFILE_REFERENCE_HEIGHT_M, lower_length_m)
            + AirFogHeightColumn(AIRFOG_PROFILE_REFERENCE_HEIGHT_M, upper_height_m, length_m - lower_length_m);
    } else {
        column = AirFogHeightColumn(lower_height_m, upper_height_m, length_m);
    }
    return profile.clear_density * column;
}

vec3 AirFogTau(AirFogMedium medium, float clear_column, float rain_tau) {
    return medium.extinction * clear_column + vec3(rain_tau);
}

vec3 AirFogOpticalDepth(AirFogDensityProfile profile, AirFogMedium medium, float direction_y, float length_m) {
    float clear_column = AirFogColumnDensity(profile, direction_y, length_m);
    float rain_tau = medium.rain_mie * profile.rain_density * length_m;
    return AirFogTau(medium, clear_column, rain_tau);
}

float AirFogSegmentLength(float depth_distance_m, float radius_m) {
    return min(depth_distance_m, radius_m);
}

// Air-fog integration radius; Distant Horizons or Voxy replaces the vanilla render distance.
float AirFogRange() {
#if defined(DISTANT_HORIZONS)
    return float(dhRenderDistance);
#elif defined(VOXY_ACTIVE)
    return float(vxRenderDistance) * 16.0;
#else
    return far;
#endif // defined(DISTANT_HORIZONS)
}

// Clear-air tail beyond the ceiling plane stays below AIR_FOG_EPIPOLAR_CLEAR_TAIL_WEIGHT;
// height-independent rain blends the endpoint back to the full length.
float AirFogEpipolarStepLength(AirFogDensityProfile profile, AirFogMedium medium, float direction_y, float length_m) {
    if (direction_y <= 0.0) return length_m;
    float anchor_height_m = max(AIRFOG_PROFILE_REFERENCE_HEIGHT_M, profile.eye_height_m);
    float ceiling_height_m = anchor_height_m + AIR_FOG_EPIPOLAR_CEILING_SCALE_HEIGHTS * AIRFOG_PROFILE_SCALE_HEIGHT_M;
    float plane_length_m = (ceiling_height_m - profile.eye_height_m) / direction_y;
    if (plane_length_m >= length_m) return length_m;
    if (profile.rain_density <= 0.0) return plane_length_m;
    vec3 tau_plane = AirFogOpticalDepth(profile, medium, direction_y, plane_length_m);
    vec3 tau_full = AirFogOpticalDepth(profile, medium, direction_y, length_m);
    vec3 transmittance_plane = exp(-tau_plane);
    vec3 transmittance_full = exp(-tau_full);
    vec3 tail_weight = (transmittance_plane - transmittance_full) / max(1.0 - transmittance_full, vec3(1e-20));
    float tail_fraction = max(tail_weight.x, max(tail_weight.y, tail_weight.z));
    float blend = smoothstep(AIR_FOG_EPIPOLAR_CLEAR_TAIL_WEIGHT, AIR_FOG_EPIPOLAR_TAIL_TOLERANCE, tail_fraction);
    return mix(plane_length_m, length_m, blend);
}

struct AirFogResult {
    vec3 transmittance;
    vec3 in_scattering;
};

struct AirFogIntegral {
    vec3 transmittance;
    vec3 scattering_ray;
    vec3 scattering_mie;
};

struct AirFogSource {
    vec3 ray;
    vec3 mie;
};

// The epipolar air-shadow ratio (program/deferred/epipolar_term.compute) must reuse this whole-ray source.
AirFogSource AirFogSourceFunction(AirFogMedium medium, float clear_column, float rain_tau, vec3 inv_tau) {
    return AirFogSource(medium.scattering_ray * clear_column * inv_tau, (medium.scattering_mie * clear_column + vec3(rain_tau)) * inv_tau);
}

// Constant source: integral S*sigma_t(s)*T(s) ds = S*(1-T(L)), in closed form.
AirFogIntegral IntegrateAirFogScattering(AirFogDensityProfile profile, AirFogMedium medium, float direction_y, float length_m) {
    float clear_column = AirFogColumnDensity(profile, direction_y, length_m);
    float rain_tau = medium.rain_mie * profile.rain_density * length_m;
    vec3 tau = AirFogTau(medium, clear_column, rain_tau);
    vec3 transmittance = exp(-tau);
    vec3 removed = 1.0 - transmittance;
    vec3 inv_tau = 1.0 / max(tau, vec3(1e-20));
    AirFogSource source = AirFogSourceFunction(medium, clear_column, rain_tau, inv_tau);
    return AirFogIntegral(transmittance, source.ray * removed, source.mie * removed);
}

// SH phase moments: Rayleigh (1,0,0.1), HG (1,g,g^2); surface irradiance uses different moments.
AirFogSource AirFogSkySource(vec3 world_dir) {
    vec3 basis_l1;
    vec4 basis_l2;
    float basis_l22;
    SkySHBasisL1(world_dir, basis_l1);
    SkySHBasisL2(world_dir, basis_l2, basis_l22);
    vec3 l0 = vec3(sky_sh_r0.x, sky_sh_g0.x, sky_sh_b0.x) * SH_Y0;
    vec3 l1 = vec3(dot(sky_sh_r0.yzw, basis_l1), dot(sky_sh_g0.yzw, basis_l1), dot(sky_sh_b0.yzw, basis_l1));
    vec3 l2 = vec3(dot(sky_sh_r1, basis_l2), dot(sky_sh_g1, basis_l2), dot(sky_sh_b1, basis_l2))
        + vec3(sky_sh_r2.x, sky_sh_g2.x, sky_sh_b2.x) * basis_l22;
    vec3 phase_moments = AIRFOG_MIE_PHASE_WEIGHT * AIRFOG_MIE_PHASE_G;
    // SH phase moments: sum(w*g) with the backward lobe negated, then sum(w*g^2).
    float mie_l1 = dot(phase_moments, vec3(1.0, 1.0, -1.0));
    float mie_l2 = dot(phase_moments * AIRFOG_MIE_PHASE_G, vec3(1.0));
    return AirFogSource(max(l0 + 0.1 * l2, vec3(0.0)), max(l0 + mie_l1 * l1 + mie_l2 * l2, vec3(0.0)));
}

// visibility is the whole-segment epipolar shadow ratio toward the light; the
// parameter exists only while the epipolar workspace does.
AirFogResult AirFogRender(vec3 world_dir, float length_m, AirFogDensityProfile profile,
        AirFogMedium medium
#if defined(AIR_EPIPOLAR_ACTIVE)
        , vec3 visibility
#endif // defined(AIR_EPIPOLAR_ACTIVE)
        ) {
    AirFogIntegral integral = IntegrateAirFogScattering(profile, medium, world_dir.y, length_m);
    vec3 ray_rgb = integral.scattering_ray * AIR_FOG_INTENSITY;
    vec3 mie_rgb = integral.scattering_mie * AIR_FOG_INTENSITY;
    float cos_theta = dot(world_dir, WorldLightDir());
    vec3 direct = (ray_rgb * PhaseRayleigh(cos_theta)
        + mie_rgb * PhaseHenyeyGreensteinTripleLobe(cos_theta, AIRFOG_MIE_PHASE_G,
            AIRFOG_MIE_PHASE_WEIGHT)) * ground_light.rgb;
#if defined(AIR_EPIPOLAR_ACTIVE)
    direct *= visibility;
#endif // defined(AIR_EPIPOLAR_ACTIVE)
    AirFogSource sky = AirFogSkySource(world_dir);
    vec3 ambient = (ray_rgb * sky.ray + mie_rgb * sky.mie) * AIR_FOG_SKY_STRENGTH;
    return AirFogResult(integral.transmittance, direct + ambient);
}

#endif // LIB_ATMOSPHERE_OPTICS_AIR_FOG_GLSL
