#ifndef LIB_GEOMETRY_SHADOW_COORDINATES_GLSL
#define LIB_GEOMETRY_SHADOW_COORDINATES_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/light_direction.glsl"

#if defined(WORLD_END)
// The End shadow basis is built from the fixed light; mat3(a, b, c) takes
// columns, so the rows END_SHADOW_RIGHT / END_SHADOW_UP / END_LIGHT_DIR are
// assembled through their components.
const vec3 END_SHADOW_RIGHT = normalize(cross(vec3(0.0, 1.0, 0.0), END_LIGHT_DIR));
const vec3 END_SHADOW_UP = cross(END_LIGHT_DIR, END_SHADOW_RIGHT);
const mat3 END_SHADOW_ROT = mat3(
    vec3(END_SHADOW_RIGHT.x, END_SHADOW_UP.x, END_LIGHT_DIR.x),
    vec3(END_SHADOW_RIGHT.y, END_SHADOW_UP.y, END_LIGHT_DIR.y),
    vec3(END_SHADOW_RIGHT.z, END_SHADOW_UP.z, END_LIGHT_DIR.z));
#endif // defined(WORLD_END)

#define DISTORT_FACTOR 0.9

vec2 GetDistortFactor(vec2 clip_pos) {
    return mix(vec2(1.0), abs(clip_pos), DISTORT_FACTOR);
}

// Inverse: ndc = 0.5 + (protected - 0.5) / SHADOW_DEPTH_SCALE.
float ProtectShadowDepth(float ndc_depth) {
    return 0.5 + SHADOW_DEPTH_SCALE * (ndc_depth - 0.5);
}

// Protected-depth gap (e.g. PCSS blocker gap or SSS thickness) -> world meters along the light direction.
float ShadowDepthGapToWorld(float protected_gap) {
    return 2.0 * protected_gap / (SHADOW_DEPTH_SCALE * max(abs(shadowProjection[2].z), 1e-6));
}

float ShadowDepthGapFromWorld(float world_gap) {
    return 0.5 * SHADOW_DEPTH_SCALE * abs(shadowProjection[2].z) * world_gap;
}

#if defined(WORLD_END)
// End shadow-view translation: the fixed basis keeps the host world-axis snap
// offset (shadowIntervalSize) as its origin; the host attitude rotation cancels.
vec3 EndShadowTranslation() {
    return END_SHADOW_ROT * (mat3(shadowModelViewInverse) * shadowModelView[3].xyz);
}
#endif // defined(WORLD_END)

vec3 WorldToShadowView(vec3 world_pos) {
#if defined(WORLD_END)
    return END_SHADOW_ROT * world_pos + EndShadowTranslation();
#else
    return mat3(shadowModelView) * world_pos + shadowModelView[3].xyz;
#endif // defined(WORLD_END)
}

vec3 WorldNormalToShadowView(vec3 normal_world) {
#if defined(WORLD_END)
    return END_SHADOW_ROT * normal_world;
#else
    return mat3(shadowModelView) * normal_world;
#endif // defined(WORLD_END)
}

// Returns undistorted clip space; PCSS offset math re-applies distortion per sample via DistortShadowClip().
vec3 ProjectToShadowClip(vec3 world_pos) {
    vec3 view_pos = WorldToShadowView(world_pos);

    vec3 clip_pos;
    clip_pos.x = shadowProjection[0].x * view_pos.x + shadowProjection[3].x;
    clip_pos.y = shadowProjection[1].y * view_pos.y + shadowProjection[3].y;
    clip_pos.z = shadowProjection[2].z * view_pos.z + shadowProjection[3].z;
    return clip_pos;
}

// Clip output is bit-identical to ProjectToShadowClip.
void ProjectToShadowPair(vec3 world_pos, out vec3 shadow_proj, out vec3 shadow_clip) {
    vec3 clip_pos = ProjectToShadowClip(world_pos);
    shadow_clip = clip_pos;

    vec2 distort_factor = GetDistortFactor(clip_pos.xy);
    clip_pos.xy /= distort_factor;
    // The shadow filter owns receiver bias for its actual sampling footprint.
    float ndc_z = clip_pos.z * 0.5 + 0.5;
    shadow_proj = vec3(clip_pos.xy * 0.5 + 0.5, ProtectShadowDepth(ndc_z));
}

vec2 DistortShadowClip(vec2 clip_pos) {
    return clip_pos / GetDistortFactor(clip_pos) * 0.5 + 0.5;
}

// Only dimensions with a shadow pass compile this; the Nether has none.
#if defined(DIM_OVERWORLD_OR_END)
vec3 ProjectForwardShadowPosition(vec3 world_pos, vec3 normal) {
    vec3 shadow_clip = ProjectToShadowClip(world_pos + normal * 0.025);
    vec2 shadow_ndc_xy = DistortShadowClip(shadow_clip.xy);
    float shadow_ndc_z = shadow_clip.z * 0.5 + 0.5 - 0.0001;
    return vec3(shadow_ndc_xy, ProtectShadowDepth(shadow_ndc_z));
}
#endif // defined(DIM_OVERWORLD_OR_END)

#endif // LIB_GEOMETRY_SHADOW_COORDINATES_GLSL
