#ifndef LIB_LIGHTING_BRDF_BRDF_GLSL
#define LIB_LIGHTING_BRDF_BRDF_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"

vec3 FresnelSchlick(float vdoth, vec3 f0) {
    return f0 + (vec3(1.0) - f0) * Pow5(1.0 - vdoth);
}

float GgxAlpha(float roughness) {
    return max(roughness * roughness, 0.002);
}

// Isotropic Trowbridge-Reitz GGX; alpha is squared perceptual roughness.
float DistributionGGX(float ndot_h, float alpha) {
    float alpha2 = alpha * alpha;
    float denominator = max(ndot_h * ndot_h * (alpha2 - 1.0) + 1.0, alpha2);
    return alpha2 / (PI * denominator * denominator);
}

// Height-correlated Smith visibility, including the 1 / (4 NdotL NdotV) term.
float VisibilitySmithGGXCorrelated(float ndotv, float ndotl, float alpha) {
    float alpha2 = alpha * alpha;
    float lambda_v = ndotl * sqrt(ndotv * ndotv * (1.0 - alpha2) + alpha2);
    float lambda_l = ndotv * sqrt(ndotl * ndotl * (1.0 - alpha2) + alpha2);
    return 0.5 / max(lambda_v + lambda_l, 1e-5);
}

float DiffuseBurley(float ndotv, float ndotl, float ldoth, float roughness) {
    float fd90 = 0.5 + 2.0 * roughness * ldoth * ldoth;
    float light_scatter = 1.0 + (fd90 - 1.0) * Pow5(1.0 - ndotl);
    float view_scatter = 1.0 + (fd90 - 1.0) * Pow5(1.0 - ndotv);
    return light_scatter * view_scatter * (1.0 / PI);
}

vec3 EvaluateDiffuseReflectance(vec3 albedo, vec3 f0, float metalness) {
    return albedo * (vec3(1.0) - f0) * (1.0 - metalness);
}

// Schlick form for an environment: the grazing target F90 drops with roughness, because a
// rough surface averages the grazing boost over its microfacet lobes; max() keeps a
// reflectance above 1 - roughness unattenuated. Equals FresnelSchlick at roughness 0.
vec3 FresnelSchlickRoughness(float ndotv, vec3 f0, float roughness) {
    vec3 f90 = max(vec3(1.0 - roughness), f0);
    return f0 + (f90 - f0) * Pow5(1.0 - ndotv);
}

vec3 EvaluateAmbientDiffuseColor(vec3 albedo, float metalness) {
    return albedo * (1.0 - metalness);
}

vec3 EvaluateEnvironmentFresnel(vec3 f0, float roughness, float metalness, float ndotv) {
    return metalness * FresnelSchlickRoughness(ndotv, f0, roughness);
}

vec3 EvaluateDirectSpecularBRDF(vec3 f0, float roughness, float ndotv, float ndotl, float ndoth, float vdoth) {
    float alpha = GgxAlpha(roughness);
    return FresnelSchlick(vdoth, f0) * DistributionGGX(ndoth, alpha)
        * VisibilitySmithGGXCorrelated(ndotv, ndotl, alpha)
        * step(1e-5, ndotv);
}

vec3 EvaluateDirectBRDF(
        vec3 albedo,
        vec3 f0,
        float roughness,
        float metalness,
        float ndotv,
        float ndotl,
        float ndoth,
        float vdoth,
        float ldoth) {
    vec3 fresnel = FresnelSchlick(vdoth, f0);
    vec3 diffuse = albedo * (vec3(1.0) - fresnel) * (1.0 - metalness) * DiffuseBurley(ndotv, ndotl, ldoth, roughness);
    return diffuse + EvaluateDirectSpecularBRDF(f0, roughness, ndotv, ndotl, ndoth, vdoth);
}

// N, V, L must be unit, same space.
vec3 EvaluateDirectBRDF(
        vec3 albedo,
        vec3 f0,
        float roughness,
        float metalness,
        vec3 normal_view,
        vec3 view_dir,
        vec3 light_dir) {
    vec3 half_dir = normalize(view_dir + light_dir);
    float ndotv = saturate(dot(normal_view, view_dir));
    float ndotl = saturate(dot(normal_view, light_dir));
    float ndoth = saturate(dot(normal_view, half_dir));
    float vdoth = saturate(dot(view_dir, half_dir));
    // H is the normalized V+L sum, so V.H == L.H and ldoth reuses vdoth.
    return EvaluateDirectBRDF(albedo, f0, roughness, metalness, ndotv, ndotl, ndoth, vdoth, vdoth) * ndotl;
}

float SmithGGXLambda(float ndotx, float alpha) {
    float a2 = alpha * alpha;
    return 0.5 * (-1.0 + sqrt(1.0 + a2 * (1.0 - ndotx * ndotx) / max(ndotx * ndotx, 1e-6)));
}

// Specular occlusion curve (Jimenez et al. 2016).
float SpecularOcclusion(float ndotv, float ao, float roughness) {
    float exponent = exp2(-16.0 * roughness - 1.0);
    return saturate(pow(ndotv + ao, exponent) - 1.0 + ao);
}

float VisibleGGXVisibility(float ndotv, float ndotl, float alpha) {
    if (ndotv <= 0.0 || ndotl <= 0.0) {
        return 0.0;
    }
    // G2/G1 simplifies to (1 + lambda_v) / (1 + lambda_v + lambda_l).
    float lambda_v = SmithGGXLambda(ndotv, alpha);
    float lambda_l = SmithGGXLambda(ndotl, alpha);
    return saturate((1.0 + lambda_v) / (1.0 + lambda_v + lambda_l));
}

vec3 VisibleGGXThroughput(vec3 f0, float vdoth, float ndotv, float ndotl, float alpha) {
    return FresnelSchlick(vdoth, f0) * VisibleGGXVisibility(ndotv, ndotl, alpha);
}

// Small-disc approximation: shrink sin(angle(N,H)) by the fraction of the
// reflection-to-light chord outside the light disc. Radius in radians.
float GetNdotHSquared(float ndotl, float ndotv, float ldotv, float light_radius) {
    float ndoth = ndotl + ndotv;
    // Opposing light/view directions make H undefined at the grazing horizon.
    float ndoth2 = saturate(ndoth * ndoth / max(2.0 + 2.0 * ldotv, 1e-6));
    float rdotl = 2.0 * ndotl * ndotv - ldotv;
    float edge = 1.0 - light_radius * inversesqrt(max(2.0 - 2.0 * rdotl, light_radius * light_radius));
    return 1.0 - (1.0 - ndoth2) * edge * edge;
}

// Same distribution as DistributionGGX, but takes (N.H)^2 directly.
float DistributionGGXNdotH2(float ndoth2, float alpha) {
    float alpha2 = alpha * alpha;
    float denominator = max(ndoth2 * (alpha2 - 1.0) + 1.0, alpha2);
    return alpha2 / (PI * denominator * denominator);
}

#endif // LIB_LIGHTING_BRDF_BRDF_GLSL
