#ifndef LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL
#define LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/core/render_scale.glsl"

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

float EncodeSquaredDepth(float screen_depth) {
    // Iris 'far' is render distance, not the clipping plane; the inverse
    // projection at screen depth 1 never truncates visible geometry.
    float normalized_depth = saturate(LinearDepthFromScreenDepth(screen_depth) * u_inv_clip_depth);
    return max(SQUARED_DEPTH_HALF_MIN, SQUARED_DEPTH_HALF_MAX * normalized_depth * normalized_depth);
}

#if defined(SSR_DEPTH_ACTIVE)
const float SSR_DEPTH_GEOMETRY_CODES = 65534.0;
const float SSR_DEPTH_CODE_MAX = 65535.0;

float EncodeSSRDepth(float screen_depth) {
    float inverse_view_depth = InverseViewDepthFromScreenDepth(screen_depth);
    float normalized_log_depth = saturate((u_ssr_depth_log2_near - log2(inverse_view_depth)) * u_ssr_depth_encode_scale);
    float geometry_code = normalized_log_depth * (SSR_DEPTH_GEOMETRY_CODES / SSR_DEPTH_CODE_MAX);
    return mix(geometry_code, 1.0, step(1.0, screen_depth));
}

float ReadInverseViewDepthSample(vec2 uv) {
#if defined(TAAU_ACTIVE)
    float encoded_depth = textureLod(usam_ssr_depth, SceneImageUV(uv, vec2(textureSize(usam_ssr_depth, 0)), SSR_DEPTH_IMAGE_SCALE), 0.0).r;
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

float RayInverseViewDepthFromScreen(float screen_depth) {
    // Reciprocal view depth stays affine even when the jittered final step
    // extends beyond the far plane; linear depth would cross its pole.
    return InverseViewDepthFromScreenDepth(screen_depth);
}

bool DepthSampleBeforeRay(float surface_inverse_view_depth, float ray_inverse_view_depth) {
    return surface_inverse_view_depth > ray_inverse_view_depth;
}
#endif // defined(SSR_DEPTH_ACTIVE)

#endif // LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL
