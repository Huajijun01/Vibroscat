#ifndef LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL
#define LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/atmosphere/atmosphere_geometry.glsl"
#include "/lib/color/color_conversion.glsl"

const float ATM_MS_RCP_SPAN = 1.0 / ATM_ATMO_MINUS_P;

#if defined(WORLD_OVERWORLD)
const float ATM_TRANSMITTANCE_HORIZON_U = 511.0 / 512.0;
const float ATM_TRANS_RHO_KNOT = sqrt(3.0 * (2.0 * ATM_PLANET_R + 3.0));

float TransmittanceLUTV(float rho) {
    float v = min(rho / (3.0 * ATM_TRANS_RHO_KNOT),
        1.0 - (ATM_H - rho) * ((2.0 / 3.0) / (ATM_H - ATM_TRANS_RHO_KNOT)));
    return v * (63.0 / 64.0) + (0.5 / 64.0);
}

// q is the signed gap from the tangent ray in projected-radius space.
// The odd extension maps occluded rays past the horizon texel center.
vec2 TransmittanceLUTU(vec2 q) {
    const float scale = (255.0 / 256.0) * (1.0 + 256.0 / 8192.0);
    return ATM_TRANSMITTANCE_HORIZON_U - scale * (q / (256.0 + abs(q)));
}

void GetTransmittanceLUTUVPair(float r, float mu, out vec2 uv_pos, out vec2 uv_neg) {
    float rho = sqrt(max((r - ATM_PLANET_R) * (r + ATM_PLANET_R), 0.0));
    float v = TransmittanceLUTV(rho);
    float b = r * mu;
    vec2 u = TransmittanceLUTU(vec2(rho + b, rho - b));
    uv_pos = vec2(u.x, v);
    uv_neg = vec2(u.y, v);
}

vec2 GetTransmittanceLUTUV(float r, float r2, float mu) {
    float rho = sqrt(max((r - ATM_PLANET_R) * (r + ATM_PLANET_R), 0.0));
    float q = rho + r * mu;
    return vec2(TransmittanceLUTU(vec2(q)).x, TransmittanceLUTV(rho));
}
#else
const float ATM_TRANSMITTANCE_HORIZON_U = 1.0;

// Parameterization ported from UE SkyAtmosphere (github.com/sebh/UnrealEngineSkyAtmosphere, MIT;
// licenses/THIRD_PARTY_NOTICES.md section 5).
vec2 GetTransmittanceLUTUV(float r, float r2, float mu) {
    float rho = sqrt(r2 - ATM_PLANET_R2);
    float discriminant = r2 * (mu * mu - 1.0) + ATM_ATMO_R2;
    float d = max(0.0, (-r * mu + sqrt(max(discriminant, 0.0))));
    float d_min = ATM_ATMO_R - r;
    float d_max = rho + ATM_H;
    float x_mu = (d - d_min) / max(d_max - d_min, 1.0e-5);
    float x_r  = rho * ATM_RCP_H;
    x_mu = x_mu * x_mu;  // square remap -> more resolution near horizon
    return vec2(x_mu, x_r);
}
#endif // defined(WORLD_OVERWORLD)

// Raw four-band in-scattering; U puts mu = +/-1 at the edge texel centers.
vec2 GetMultiScatterLUTUV(float r, float mu) {
    float den = saturate(0.875 * abs(mu) + 0.125);
    float inv_den = 1.0 / den;
    float gain = 0.2421875 * inv_den + 0.2421875;
    float u = mu * gain + 0.5;
    float v = saturate((r - ATM_PLANET_R) * ATM_MS_RCP_SPAN);
#if defined(WORLD_OVERWORLD)
    // The first row is sea level, including for samples from the dipped sky march.
    v = v * (31.0 / 32.0) + (0.5 / 32.0);
#endif // defined(WORLD_OVERWORLD)
    return vec2(u, v);
}

vec4 SampleTransmittance(sampler2D lut_tex, float r, float r2, float mu) {
    vec2 uv = GetTransmittanceLUTUV(r, r2, mu);
    if (uv.x > ATM_TRANSMITTANCE_HORIZON_U) {
        return vec4(0.0);
    }
    return textureLod(lut_tex, uv, 0.0);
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
    return saturate(SpectralFractionToLinearRec2020(segment_transmittance));
}

#endif // LIB_ATMOSPHERE_LUT_TRANSMITTANCE_GLSL
