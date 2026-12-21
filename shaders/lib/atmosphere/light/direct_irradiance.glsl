#ifndef LIB_ATMOSPHERE_LIGHT_DIRECT_IRRADIANCE_GLSL
#define LIB_ATMOSPHERE_LIGHT_DIRECT_IRRADIANCE_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/atmosphere/lut/transmittance.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(WORLD_END)
// End key source spectrum
const vec4 ATM_SOLAR = vec4(0.101949282, 0.019706046, 0.055280773, 0.046019821);
#elif defined(WORLD_OVERWORLD)
// CIE D65 at 450/510/580/650 nm, scaled by 175.79 / integral(D65 * y_bar) in nm.
const vec4 ATM_SOLAR = vec4(1.94650112, 1.79335357, 1.59349318, 1.33129577);

// Moonlight irradiance (W/m2/nm), tinted toward blue-gray.
const vec4 ATM_MOON_IRR = vec4(4.0, 2.0, 1.0, 0.7) * 0.002;

// Linear radiance calibration, separate from the display exposure and tonemap.
const float ATM_EXPOSURE = 0.05;

// Radius in km; horizon visibility and sun/moon handover are the caller's policy.
vec3 AtmosphereDirectIrradianceAt(float radius_km, float radius_squared_km, float light_mu, vec4 irradiance) {
    vec4 transmittance = SampleTransmittance(utex_tslut, radius_km, radius_squared_km, light_mu);
    return SpectralToLinearAP1(transmittance * irradiance) * ATM_EXPOSURE;
}
#endif // defined(WORLD_END)

#endif // LIB_ATMOSPHERE_LIGHT_DIRECT_IRRADIANCE_GLSL
