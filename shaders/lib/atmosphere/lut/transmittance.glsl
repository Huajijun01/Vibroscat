#ifndef LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL
#define LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/color/color_conversion.glsl"

// Height knots concentrate rows where the extinction profile changes fastest.
#if defined(WORLD_OVERWORLD)
const float ATM_TRANS_KNOT_KM = 3.0;
const float ATM_TRANS_KNOT_ROW = 21.0;
#elif defined(WORLD_END)
const float ATM_TRANS_KNOT_KM = 36.0;
const float ATM_TRANS_KNOT_ROW = 42.0;
#endif // defined(WORLD_OVERWORLD)
const float ATM_TRANS_KNOT_RHO = sqrt(ATM_TRANS_KNOT_KM * (2.0 * ATM_PLANET_R + ATM_TRANS_KNOT_KM));
const float ATM_TRANS_LOWER_SLOPE = ATM_TRANS_KNOT_ROW / (64.0 * ATM_TRANS_KNOT_RHO);
const float ATM_TRANS_UPPER_SLOPE = (63.0 - ATM_TRANS_KNOT_ROW) / (64.0 * (ATM_H - ATM_TRANS_KNOT_RHO));
const float ATM_TRANS_UPPER_BIAS = 63.5 / 64.0 - ATM_H * ATM_TRANS_UPPER_SLOPE;

// Parameterization ported from UE SkyAtmosphere (github.com/sebh/UnrealEngineSkyAtmosphere, MIT;
// licenses/THIRD_PARTY_NOTICES.md section 5).
// b = r * mu. The xy and zy pairs address opposite directions at the same radius.
// Test b against -rho separately because even the tangent maps inside the texture.
vec3 GetTransmittanceLUTUV(float r, float r2, float b, float rho) {
    float d_min = ATM_ATMO_R - r;
    float d_base = sqrt(max(b * b + (ATM_ATMO_R2 - r2), 0.0)) - d_min;
    float span = rho + (ATM_H - d_min);
    vec2 offset_km = d_base + vec2(-b, b);
#if defined(WORLD_END)
    // Reserve the last 80 intervals for the outer eighth of the chord range.
    vec2 x = offset_km / span;
    vec2 u = max((200.0 / 256.0) * x + 0.5 / 256.0, (640.0 / 256.0) * x - 384.5 / 256.0);
#elif defined(WORLD_OVERWORLD)
    vec2 u = offset_km * ((255.0 / 256.0) / span) + 0.5 / 256.0;
#endif // defined(WORLD_END)
    float v = min(rho * ATM_TRANS_LOWER_SLOPE + 0.5 / 64.0, rho * ATM_TRANS_UPPER_SLOPE + ATM_TRANS_UPPER_BIAS);
    return vec3(u.x, v, u.y);
}

vec2 GetMultiScatterLUTUV(float r, float mu) {
    float height_km = r - ATM_PLANET_R;
#if defined(WORLD_OVERWORLD)
    // The two rational branches meet at mu = -0.1. Map their endpoints to columns 0 and 31.
    const float t_min = -9.0 / 82.0;
    const float t_max = 22.0 / 53.0;
    const float scale = (31.0 / 32.0) / (t_max - t_min);
    float t = (mu + 0.1) / max(1.15 + 1.5 * mu, 0.2 - 8.0 * mu);
    float u = t * scale + (0.5 / 32.0 - t_min * scale);

    // The signed bake spans -8 to 120 km, with one row per km up to +2 km.
    const float middle_slope = 14.0 / (46.0 * 32.0);
    const float upper_slope = 7.0 / (72.0 * 32.0);
    float middle = height_km * middle_slope + (10.5 / 32.0 - 2.0 * middle_slope);
    float upper = height_km * upper_slope + (24.5 / 32.0 - 48.0 * upper_slope);
    float v = min(height_km * (1.0 / 32.0) + 8.5 / 32.0, min(middle, upper));
#elif defined(WORLD_END)
    // Rows 0 through 22 coincide with the quadratic height ladder of the environment response.
    float u = (15.5 / 32.0) * mu + 0.5;
    float s = sqrt(height_km) * (1.0 / sqrt(ATM_ATMO_MINUS_P));
    float v = min((55.0 / 32.0) * s + 0.5 / 32.0, (15.0 / 32.0) * s + 16.5 / 32.0);
#endif // defined(WORLD_OVERWORLD)
    return vec2(u, v);
}

vec4 SampleTransmittance(sampler2D lut_tex, float r, float r2, float mu) {
    float rho = sqrt(r2 - ATM_PLANET_R2);
    float b = r * mu;
    if (b < -rho) return vec4(0.0);
    return textureLod(lut_tex, GetTransmittanceLUTUV(r, r2, b, rho).xy, 0.0);
}

vec4 SampleMultiScatter(sampler2D lut_tex, float r, float mu) {
    return textureLod(lut_tex, GetMultiScatterLUTUV(r, mu), 0.0);
}

// UE GetTransmittance scheme: miss T(r, mu)/T(r_d, mu_d), hit T(r_d, -mu_d)/T(r, -mu). The LUT
// stores the full chord, so the miss branch is valid for dir.y < 0.
vec3 AtmosphereTransmittanceToSurface(vec3 surface_pos, vec3 view_dir, float surface_r, bool ground_hit, vec4 camera_transmittance) {
    float surface_mu = dot(surface_pos, view_dir) / surface_r;
    vec4 numerator;
    vec4 denominator;
    if (ground_hit) {
        numerator = SampleTransmittance(utex_tslut, surface_r, surface_r * surface_r, -surface_mu);
        denominator = camera_transmittance;
    } else {
        numerator = camera_transmittance;
        denominator = SampleTransmittance(utex_tslut, surface_r, surface_r * surface_r, surface_mu);
    }
    // Caller shares the camera lookup across both layers; tslut decodes in [0,1], so the ratio never goes negative.
    vec4 segment_transmittance = saturate(numerator / max(denominator, vec4(1.0e-5)));
    return saturate(SpectralFractionToLinearAP1(segment_transmittance));
}

#endif // LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL
