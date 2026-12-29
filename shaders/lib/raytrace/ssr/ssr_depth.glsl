#ifndef LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL
#define LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/geometry/scene_depth.glsl"
#include "/lib/core/math_scalar.glsl"

// Squared depth halves FP16 relative distance error; scaled to the largest
// finite half (65504) so near surfaces stay out of subnormals. Sky encodes to
// the clipping-depth endpoint and passes ordinary depth comparisons without a separate rejection.
const float SQUARED_DEPTH_HALF_MAX = 65504.0;
const float SQUARED_DEPTH_HALF_MIN = 5.960464477539063e-8;
const float SQUARED_DEPTH_HALF_RCP_SQRT = 0.0039072041399776936;  // inversesqrt(65504)

#if defined(SSR_QUARTER_DEPTH_ACTIVE)
const float SSR_DEPTH_IMAGE_SCALE = 0.25;
#else
const float SSR_DEPTH_IMAGE_SCALE = 1.0;
#endif // defined(SSR_QUARTER_DEPTH_ACTIVE)

float EncodeSquaredDepth(float view_depth_m) {
    // Iris 'far' is render distance, not the clipping plane; the unified
    // inverse clip far covers the common native, DH and Voxy interval.
    float normalized_depth = saturate(view_depth_m * u_inv_clip_depth);
    return max(SQUARED_DEPTH_HALF_MIN, SQUARED_DEPTH_HALF_MAX * normalized_depth * normalized_depth);
}

#if defined(SSR_DEPTH_ACTIVE)
const float SSR_DEPTH_GEOMETRY_CODES = 65534.0;
const float SSR_DEPTH_CODE_MAX = 65535.0;

float EncodeSSRDepth(float screen_depth, bool is_distant) {
    float inverse_view_depth = SceneInverseViewDepth(screen_depth, is_distant);
    float normalized_log_depth = saturate((u_ssr_depth_log2_near - log2(inverse_view_depth)) * u_ssr_depth_encode_scale);
    float geometry_code = normalized_log_depth * (SSR_DEPTH_GEOMETRY_CODES / SSR_DEPTH_CODE_MAX);
    return mix(geometry_code, 1.0, step(1.0, screen_depth));
}

float ReadInverseViewDepthSample(vec2 uv, vec4 depth_mapping) {
#if defined(TAAU_ACTIVE)
    vec2 mapped_uv = clamp(uv * depth_mapping.xy, vec2(0.5), depth_mapping.xy - 0.5) * depth_mapping.zw;
    float encoded_depth = textureLod(usam_ssr_depth, mapped_uv, 0.0).r;
#else
    float encoded_depth = textureLod(usam_ssr_depth, uv, 0.0).r;
#endif // defined(TAAU_ACTIVE)
    // Geometry uses codes 0..65534; the sky code 1.0 sits above that range and
    // decodes at or below the clip-endpoint reciprocal depth.
    return exp2(u_ssr_depth_log2_near - encoded_depth * u_ssr_depth_decode_scale);
}

bool DepthSampleIsSky(float inverse_view_depth) {
    return inverse_view_depth <= u_inv_clip_depth;
}

float SSRRayInverseDepth(float ray_depth) {
#if defined(DISTANT_SCENE_ACTIVE)
    return ray_depth;
#else
    return SceneInverseViewDepth(ray_depth, false);
#endif // defined(DISTANT_SCENE_ACTIVE)
}

bool DepthSampleBeforeRay(float surface_inverse_view_depth, float ray_inverse_view_depth) {
    return surface_inverse_view_depth > ray_inverse_view_depth;
}
#endif // defined(SSR_DEPTH_ACTIVE)

#endif // LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL
