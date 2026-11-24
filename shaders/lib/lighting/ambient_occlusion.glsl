#ifndef LIB_LIGHTING_AMBIENT_OCCLUSION_GLSL
#define LIB_LIGHTING_AMBIENT_OCCLUSION_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#if defined(GTAO)
#include "/lib/lighting/ao_reconstruction.glsl"
#endif

// Shared by standalone AO and RSM; RSM filters AO-weighted irradiance, not AO
// separately.
vec3 ApplySurfaceAO(float screen_ao, vec3 albedo) {
    screen_ao = saturate(screen_ao);
    if (GTAO_STRENGTH != 1.0) screen_ao = pow(screen_ao, GTAO_STRENGTH);
#ifdef GTAO_MULTIBOUNCE
    // Jimenez et al. 2016, albedo-dependent multiple-bounce AO.
    vec3 a = 2.0404 * albedo - 0.3324;
    vec3 b = -4.7951 * albedo + 0.6417;
    vec3 c = 2.7552 * albedo + 0.6903;
    return max(vec3(screen_ao), ((screen_ao * a + b) * screen_ao + c) * screen_ao);
#endif
    return vec3(screen_ao);
}

// One surface AO for every indirect term: reconstructed GTAO when active,
// vanilla vertex AO otherwise. GI replaces only its own ambient term's
// visibility; the fallback ambient and torch light keep this AO.
vec3 ResolveSurfaceAO(ivec2 texel, float scene_depth, vec2 normal_oct,
        vec3 albedo, float vertex_ao, bool is_hand) {
    if (is_hand) return vec3(1.0);
#if defined(GTAO)
    return ApplySurfaceAO(ReconstructAO(texel, scene_depth, normal_oct), albedo);
#else
    return vec3(vertex_ao);
#endif
}

#endif // LIB_LIGHTING_AMBIENT_OCCLUSION_GLSL
