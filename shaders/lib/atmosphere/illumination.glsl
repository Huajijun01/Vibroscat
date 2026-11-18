#ifndef LIB_ATMOSPHERE_ILLUMINATION_GLSL
#define LIB_ATMOSPHERE_ILLUMINATION_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/spectral.glsl"
#include "/lib/atmosphere/transmittance.glsl"

#if defined(WORLD_END)
// End key irradiance: remnant-cone integral of the supernova panorama, source-relative
// like END_RADIANCE_SCALE (tools/bake_end_atmosphere_luts.py).
const vec4 ATM_SOLAR = vec4(0.049916178, 0.010149627, 0.022849535, 0.007808981);
#else
// TOA solar irradiance (W/m2/nm).
const vec4 ATM_SOLAR = vec4(2.01085377, 1.92558253, 1.85678685, 1.56775546);
#endif

// Moonlight irradiance (W/m2/nm).
const vec4 ATM_MOON_IRR = vec4(3.0, 2.0, 1.0, 1.0) * 0.002;

// Linear radiance calibration, separate from the display exposure and tonemap.
const float ATM_EXPOSURE = 0.05;

// Radius in km; horizon visibility and sun/moon handover are the caller's policy.
vec3 AtmosphereDirectIrradianceAt(float radius_km, float radius_squared_km, float light_mu,
    vec4 irradiance
) {
    vec4 transmittance = SampleTransmittance(utex_tslut, radius_km, radius_squared_km, light_mu);
    return SpectralToLinearSRGBWhiteBalanced(transmittance * irradiance) * ATM_EXPOSURE;
}

#endif // LIB_ATMOSPHERE_ILLUMINATION_GLSL
