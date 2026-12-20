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
float ReadDepthSample(vec2 uv) {
#if defined(TAAU_ACTIVE)
    float encoded_depth = textureLod(usam_ssr_depth, SceneImageUV(uv, vec2(textureSize(usam_ssr_depth, 0)), SSR_DEPTH_IMAGE_SCALE), 0.0).r;
#else
    float encoded_depth = textureLod(usam_ssr_depth, uv, 0.0).r;
#endif // defined(TAAU_ACTIVE)
    // The CPU folds the inverse-depth row-sum divide into u_squared_depth_decode.
    return sqrt(encoded_depth) * u_squared_depth_decode;
}

bool DepthSampleIsSky(float depth_sample) {
    // Same positive-domain product form as DepthSampleBeforeRay below.
    return depth_sample * u_inv_clip_depth >= 1.0;
}

float RayDepthFromScreen(float screen_depth) {
    // Reciprocal view depth stays affine even when the jittered final step
    // extends beyond the far plane; linear depth would cross its pole.
    return InverseViewDepthFromScreenDepth(screen_depth);
}

bool DepthSampleBeforeRay(float surface_depth, float ray_depth) {
    // Encoded depths carry a strictly positive floor, so 1/d > r and r*d < 1
    // select identically; the product form trades the divide for a multiply
    // (boundaries may flip within 1 ulp).
    return ray_depth * surface_depth < 1.0;
}
#endif // defined(SSR_DEPTH_ACTIVE)

#endif // LIB_RAYTRACE_SSR_SSR_DEPTH_GLSL
