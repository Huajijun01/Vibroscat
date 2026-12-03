#ifndef LIB_GEOMETRY_COORDINATE_TRANSFORMS_GLSL
#define LIB_GEOMETRY_COORDINATE_TRANSFORMS_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

vec3 ViewToWorldSpace(vec3 view_pos) {
    return (gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz;
}

// Camera-relative world means feet-player space, whose origin sits at the
// player's head; the eye is offset by gbufferModelViewInverse[3] (~1.62 m
// standing, bobbing/swimming included). Close-range direction and distance
// math against depth-reconstructed positions must subtract this offset.
vec3 EyePositionWorldSpace() {
    return u_eye_world_pos;
}

vec3 WorldToViewSpace(vec3 sp) {
    return (gbufferModelView * vec4(sp, 1.0)).xyz;
}

// Bit-identical to the full mat4 product: the game's symmetric projection
// keeps rows 0/1 diagonal-only and rows 2/3 zw-only, and TAA jitter reaches
// the matrix-free gl_Position offset, never the matrix. The same sparse
// structure is load-bearing in ViewToNDC, LinearDepthFromScreenDepth, and
// PreviousScreenToView.
vec3 NDCToViewSparse(vec2 ndc_xy, float ndc_z) {
    vec3 view_h = vec3(
        gbufferProjectionInverse[0][0] * ndc_xy.x,
        gbufferProjectionInverse[1][1] * ndc_xy.y,
        gbufferProjectionInverse[2][2] * ndc_z + gbufferProjectionInverse[3][2]);
    return view_h / (gbufferProjectionInverse[2][3] * ndc_z + gbufferProjectionInverse[3][3]);
}

vec3 NDCToView(vec3 ndc) {
    return NDCToViewSparse(ndc.xy, ndc.z);
}

vec3 WorldRayFromScreenUV(vec2 uv) {
    return normalize(mat3(gbufferModelViewInverse) * NDCToView(vec3(uv * 2.0 - 1.0, 1.0)));
}

vec3 ViewToNDC(vec3 view_pos) {
    vec3 clip = vec3(
        gbufferProjection[0][0] * view_pos.x,
        gbufferProjection[1][1] * view_pos.y,
        gbufferProjection[2][2] * view_pos.z + gbufferProjection[3][2]);
    return clip / -view_pos.z;
}

// Callers pass the pass-local matrix; gbufferProjection is the unscaled world
// projection. gl_ProjectionMatrix's MC_HAND_DEPTH clip-Z scale (gbuffers_hand(_water))
// left-multiplies row scales and leaves w untouched, so the sparse form stays valid.
vec4 ViewToClip(mat4 projection, vec3 view_pos) {
    return vec4(projection[0].x * view_pos.x, projection[1].y * view_pos.y, projection[2].z * view_pos.z + projection[3].z, -view_pos.z);
}

vec3 DepthToWorldPos(vec2 uv, float depth) {
    vec3 view_pos = NDCToView(vec3(uv * 2.0 - 1.0, depth * 2.0 - 1.0));
    return (gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz;
}

vec3 DepthToWorldPosView(vec2 uv, float depth, out vec3 view_pos) {
    view_pos = NDCToView(vec3(uv * 2.0 - 1.0, depth * 2.0 - 1.0));
    return (gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz;
}

// Input is screen xy + screen depth z; world positions apply the camera delta,
// view-model positions such as the first-person hand do not.
vec3 ToPrevious(vec3 closest_to_camera, bool apply_camera_delta) {
    vec3 view_pos = NDCToViewSparse(closest_to_camera.xy * 2.0 - 1.0, closest_to_camera.z * 2.0 - 1.0);
    vec4 pos = vec4((gbufferModelViewInverse * vec4(view_pos, 1.0)).xyz, 1.0);
    if (apply_camera_delta) {
        pos.xyz += u_camera_delta;
    }
    pos = gbufferPreviousModelView * pos;
    pos = gbufferPreviousProjection * pos;
    pos /= pos.w;
    return pos.xyz * 0.5 + 0.5;
}

// World position (camera-relative) to the previous frame's clip position; the
// previous view position is returned for callers that validate against it.
vec4 PreviousClipFromWorld(vec3 world_pos, out vec3 previous_view) {
    previous_view = (gbufferPreviousModelView * vec4(world_pos + u_camera_delta, 1.0)).xyz;
    return gbufferPreviousProjection * vec4(previous_view, 1.0);
}

// Legacy overload without material classification; hand-aware callers must use the explicit overload.
vec3 ToPrevious(vec3 closest_to_camera) {
    return ToPrevious(closest_to_camera, closest_to_camera.z >= 0.56);
}

vec3 ViewFromNDCDepth(vec2 ndc_xy, float depth_view, mat4 projection) {
    vec2 ray_xy = (ndc_xy + projection[2].xy) / vec2(projection[0].x, projection[1].y);
    return vec3(ray_xy, -1.0) * depth_view;
}

vec3 PreviousScreenToView(vec3 screen_position) {
    vec3 ndc = screen_position * 2.0 - 1.0;
    float view_depth = gbufferPreviousProjection[3].z / (ndc.z + gbufferPreviousProjection[2].z);
    return ViewFromNDCDepth(ndc.xy, view_depth, gbufferPreviousProjection);
}

// Reciprocal of positive |view z|, via the analytic inverse of the perspective projection.
float InverseViewDepthFromScreenDepth(float screen_depth) {
    screen_depth = screen_depth * 2.0 - 1.0;
    return screen_depth * gbufferProjectionInverse[2][3] + gbufferProjectionInverse[3][3];
}

vec4 InverseViewDepthFromScreenDepth(vec4 screen_depth) {
    screen_depth = screen_depth * 2.0 - 1.0;
    return screen_depth * gbufferProjectionInverse[2][3] + gbufferProjectionInverse[3][3];
}

// Returns |view z| (positive distance).
float LinearDepthFromScreenDepth(float screen_depth) {
    return 1.0 / InverseViewDepthFromScreenDepth(screen_depth);
}

vec4 LinearDepthFromScreenDepth(vec4 screen_depth) {
    return 1.0 / InverseViewDepthFromScreenDepth(screen_depth);
}

// No depth fetch: valid for the world gbuffer projection only (symmetric form, clip.w = -view.z,
// so gl_FragCoord.w recovers view depth). u_render_pixel_size already handles TAAU scaling;
// TAA jitter is subtracted here because the vertex stage added it to clip XY, not the matrix.
vec3 ReconstructGbufferViewRay(vec2 pixel_position) {
    vec2 ndc_xy = pixel_position * u_render_pixel_size * 2.0 - 1.0;
#ifdef TAA
    ndc_xy -= u_taa_offset;
#endif // TAA
    vec2 inverse_diagonal = vec2(gbufferProjectionInverse[0][0], gbufferProjectionInverse[1][1]);
    return vec3(ndc_xy * inverse_diagonal, -1.0);
}

vec3 ReconstructGbufferViewPosition(vec4 frag_coord) {
    return ReconstructGbufferViewRay(frag_coord.xy) / frag_coord.w;
}

// Forward exit parameter t where a perspective ray leaves the [-1,1]^2 NDC
// rect. t is in the caller's homogeneous ray parametrization
// (o.xy + t*d.xy)/(o.w + t*d.w); a zero denominator (ray parallel to the
// edge pair) is skipped. Returns fallback_t when no edge is crossed forward,
// so callers keep one min() chain with their remaining extent limits.
float ClipRayScreenExitT(vec4 origin_clip, vec4 direction_clip, float fallback_t) {
    vec2 t1 = (vec2(1.0) * origin_clip.w - origin_clip.xy) / (direction_clip.xy - vec2(1.0) * direction_clip.w);
    vec2 t2 = (vec2(-1.0) * origin_clip.w - origin_clip.xy) / (direction_clip.xy - vec2(-1.0) * direction_clip.w);
    float exit_t = fallback_t;
    if (t1.x > 0.0) exit_t = min(exit_t, t1.x);
    if (t1.y > 0.0) exit_t = min(exit_t, t1.y);
    if (t2.x > 0.0) exit_t = min(exit_t, t2.x);
    if (t2.y > 0.0) exit_t = min(exit_t, t2.y);
    return exit_t;
}

// Unlike ClipRayScreenExitT this keeps the ray's true clip w (perspective NDC z
// is rational in t), so the crossing solve stays exact for a projected ray
// instead of a flat w=1 chord. Non-positive crossings return fallback_t.
vec2 ClipRayScreenCoordT(vec4 origin_clip, vec4 direction_clip, float target_coord, float fallback_t) {
    vec2 t = (target_coord * origin_clip.ww - origin_clip.xy) / (direction_clip.xy - target_coord * direction_clip.ww);
    return mix(t, vec2(fallback_t), step(t, vec2(0.0)));
}

#endif // LIB_GEOMETRY_COORDINATE_TRANSFORMS_GLSL
