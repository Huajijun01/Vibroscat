#ifndef LIB_ATMOSPHERE_LUT_MULTISCATTER_LUT_GLSL
#define LIB_ATMOSPHERE_LUT_MULTISCATTER_LUT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"

// MS UV parameterization ported from UE SkyAtmosphere (MIT); see
// licenses/THIRD_PARTY_NOTICES.md section 5.

// MS LUT bake geometry: V spans the asset's signed bake altitude linearly; ATM_HORIZON_DIP selects
// the asset pair. Bake depth is a property of the asset, not of ATM_HORIZON_DIP_SCALE.
// The End pair is dip-free (sky-baker manifest horizon_dip_km = 0).
#if defined(WORLD_END)
const float ATM_MS_BAKE_DIP_KM = 0.0;
#elif defined(ATM_HORIZON_DIP)
const float ATM_MS_BAKE_DIP_KM = 8.0;
#else
const float ATM_MS_BAKE_DIP_KM = 0.0;
#endif // defined(WORLD_END)
const float ATM_MS_SPAN_KM = ATM_ATMO_MINUS_P + ATM_MS_BAKE_DIP_KM;
const float ATM_MS_RCP_SPAN = 1.0 / ATM_MS_SPAN_KM;

// MS LUT: raw 4-wave radiance in RGBA16F (32x32), no per-channel normalization; sampled values are
// absolute spectral radiance. The u axis is horizon-concentrated (see GetMultiScatterLUTUV).

// Bake contract: u = 0.5 + (31/64) * mu * (0.5 + 4 / (1 + 7*abs(mu))), knots at edge texel centers,
// no half-texel remap. V takes the real signed radius (see ATM_MS_BAKE_DIP_KM).
vec2 GetMultiScatterLUTUV(float r, float mu) {
    float den = saturate(0.875 * abs(mu) + 0.125);
    float inv_den = 1.0 / den;
    float gain = 0.2421875 * inv_den + 0.2421875;
    float u = mu * gain + 0.5;
    return vec2(u, saturate((r - ATM_PLANET_R + ATM_MS_BAKE_DIP_KM) * ATM_MS_RCP_SPAN));
}

vec4 SampleMultiScatter(sampler2D lut_tex, float r, float mu) {
    return textureLod(lut_tex, GetMultiScatterLUTUV(r, mu), 0.0);
}

#endif // LIB_ATMOSPHERE_LUT_MULTISCATTER_LUT_GLSL
