#ifndef LIB_SHADOW_FORWARD_PROJECTION_GLSL
#define LIB_SHADOW_FORWARD_PROJECTION_GLSL

#include "/lib/core/coordinates.glsl"

vec3 ProjectForwardShadowPosition(vec3 world_pos, vec3 normal) {
#if defined(WORLD_NETHER)
    return vec3(0.0);
#else
    vec3 shadow_clip = ProjectToShadowClip(world_pos + normal * 0.025);
    vec2 shadow_ndc_xy = DistortShadowClip(shadow_clip.xy);
    float shadow_ndc_z = shadow_clip.z * 0.5 + 0.5 - 0.0001;
    return vec3(shadow_ndc_xy, ProtectShadowDepth(shadow_ndc_z));
#endif
}

#endif // LIB_SHADOW_FORWARD_PROJECTION_GLSL
