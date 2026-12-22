#ifndef LIB_ATMOSPHERE_OPTICS_SPECTRAL_MEDIUM_GLSL
#define LIB_ATMOSPHERE_OPTICS_SPECTRAL_MEDIUM_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/atmosphere/optics/phase.glsl"

struct AtmosphereMedia {
    vec4 sigma_s_ray;
    vec4 sigma_s_mie;
    vec4 sigma_e_mie;
    vec4 sigma_a_ozone;
    vec4 sigma_t;
    vec4 sigma_s;
};

#if defined(WORLD_END)
const float END_GAS_SCALE_H_KM = 4.4;
const float END_DUST_SCALE_H_KM = 2.0;
const vec4 END_RAYLEIGH_KM_INV = vec4(0.110051163644, 0.0667058603163, 0.0398779403905, 0.0252808264650);
const vec4 END_DUST_EXTINCTION_KM_INV = vec4(0.48, 0.462, 0.4416, 0.4192);
const vec4 END_DUST_SCATTERING_KM_INV = vec4(0.123565714285, 0.14454825, 0.165915428571, 0.186424228571);
const vec4 END_GAS_ABSORPTION_KM_INV = vec4(0.00332527472527, 0.00427884615384, 0.0166263736264, 0.0508571428572);
const vec4 ATM_GROUND_ALBEDO = vec4(0.37855829347, 0.548243832072, 0.930696007855, 0.21600792184);
const vec3 END_DUST_PHASE_G = vec3(0.8, 0.5, 0.3);
const vec3 END_DUST_PHASE_WEIGHT = vec3(0.45, 0.45, 0.10);

float AtmMiePhase(float cos_theta) {
    return PhaseHenyeyGreensteinTripleLobe(cos_theta, END_DUST_PHASE_G, END_DUST_PHASE_WEIGHT);
}

AtmosphereMedia AtmosphereMediaAt(float radius_km) {
    float height_km = radius_km - ATM_PLANET_R;
    float gas = exp(-height_km / END_GAS_SCALE_H_KM);
    float dust = exp(-height_km / END_DUST_SCALE_H_KM);
    AtmosphereMedia media;
    media.sigma_s_ray = END_RAYLEIGH_KM_INV * gas;
    media.sigma_s_mie = END_DUST_SCATTERING_KM_INV * dust;
    media.sigma_e_mie = END_DUST_EXTINCTION_KM_INV * dust;
    media.sigma_a_ozone = END_GAS_ABSORPTION_KM_INV * gas;
    media.sigma_s = media.sigma_s_ray + media.sigma_s_mie;
    media.sigma_t = media.sigma_s_ray + media.sigma_e_mie + media.sigma_a_ozone;
    return media;
}
#else

// Four-band coefficients in km^-1 at 450, 510, 580 and 650 nm.
// The upper aerosol spectrum includes its fitted scale at the 2 km transition.
const vec4 ATM_SIGMA_S_RAY = vec4(0.03295004782, 0.01997217671, 0.01193971967, 0.00756924701);
const vec4 ATM_MIE_SURFACE_S = vec4(0.06434626733, 0.05468135942, 0.04556833778, 0.03818930549);
const vec4 ATM_MIE_SURFACE_E = vec4(0.07117713895, 0.06070646268, 0.05091077371, 0.04305160993);
const vec4 ATM_MIE_UPPER_S = vec4(0.002915622701, 0.002553891511, 0.002214436640, 0.001941252354);
const vec4 ATM_MIE_UPPER_E = vec4(0.003323017263, 0.002926848534, 0.002557210955, 0.002261326360);
const vec4 ATM_SULFATE_S = vec4(0.000273793782, 0.000253637279, 0.000230804266, 0.000208948103);
const vec4 ATM_SULFATE_E = vec4(0.000273793789, 0.000253637286, 0.000230804287, 0.000208948139);
const vec4 ATM_OZONE_SIGMA = vec4(0.0000171, 0.000158, 0.000455, 0.000242);

// Phase weights sum to 1, so the blend stays a normalized phase; formulas in /lib/atmosphere/optics/phase.glsl.
const float ATM_MIE_KN_E = 200.0;
// 1 / sphere integral of the K-N shape at ATM_MIE_KN_E, double precision.
const float ATM_MIE_KN_NORM = 4.9321931418319;
const float ATM_MIE_KN_WEIGHT = 0.1;
const float ATM_MIE_MID_G = 0.5;
const float ATM_MIE_MID_WEIGHT = 0.7;
const float ATM_MIE_BACK_G = 0.3;
const float ATM_MIE_BACK_WEIGHT = 0.2;

float AtmMiePhase(float cos_theta) {
    return ATM_MIE_KN_WEIGHT * PhaseKleinNishina(cos_theta, ATM_MIE_KN_E, ATM_MIE_KN_NORM)
        + ATM_MIE_MID_WEIGHT * PhaseHenyeyGreenstein(cos_theta, ATM_MIE_MID_G)
        + ATM_MIE_BACK_WEIGHT * PhaseHenyeyGreenstein(cos_theta, -ATM_MIE_BACK_G);
}

// Number density in 10^12 molecules per cm^3.
float OzoneDensity(float height_km) {
    float rise = max(0.623053433, 0.294688357 * height_km - 1.70443781);
    rise = max(rise, 0.447973845 * height_km - 4.10980497);
    float tail = max(2.34252146 - 0.036221489 * height_km, 0.0);
    return min(min(rise, 4.77532417), Pow4(tail));
}

AtmosphereMedia AtmosphereMediaAt(float r) {
    // Only the tropospheric correction stops at sea level. The horizon dip uses signed height.
    float height_km = r - ATM_PLANET_R;
    float lower_km = clamp(height_km, 0.0, 11.0);
    float above_lower_km = max(height_km - 11.0, 0.0);
    float log_density = -0.192359339 * height_km
        + lower_km * (0.0465943843 - 0.00089864169 * lower_km)
        - 0.0341742160 * above_lower_km
        + 0.0402152982 * max(height_km - 40.0, 0.0);
    float ray_density = exp2(log_density);

    // The blend has a nonzero left slope at the sharp 2 km aerosol boundary.
    float t = saturate(0.846078353 * height_km - 0.692156707);
    float weight = t * t * (2.0 - t);
    float aerosol = ray_density * (1.0 - 0.0145734917 * lower_km) * saturate(12.0 - height_km);
    float sulfate = min(above_lower_km, max((35.0 - height_km) * (1.0 / 23.0), 0.0));

    AtmosphereMedia media;
    media.sigma_s_ray = ray_density * ATM_SIGMA_S_RAY;
    media.sigma_s_mie = aerosol * mix(ATM_MIE_SURFACE_S, ATM_MIE_UPPER_S, weight) + sulfate * ATM_SULFATE_S;
    media.sigma_e_mie = aerosol * mix(ATM_MIE_SURFACE_E, ATM_MIE_UPPER_E, weight) + sulfate * ATM_SULFATE_E;
    media.sigma_a_ozone = OzoneDensity(height_km) * ATM_OZONE_SIGMA;
    // Fixed association (Rayleigh + Mie first, then ozone): one rounding path.
    media.sigma_t = (media.sigma_s_ray + media.sigma_e_mie) + media.sigma_a_ozone;
    media.sigma_s = media.sigma_s_ray + media.sigma_s_mie;
    return media;
}

#endif // defined(WORLD_END)

#endif // LIB_ATMOSPHERE_OPTICS_SPECTRAL_MEDIUM_GLSL
