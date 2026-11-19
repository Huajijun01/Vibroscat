#ifndef LIB_SHADOW_FORWARD_SAMPLING_GLSL
#define LIB_SHADOW_FORWARD_SAMPLING_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/cloud/shadow.glsl"
#include "/lib/shadow/filter.glsl"

float ApplyForwardCloudShadow(float visibility, vec3 view_pos) {
#if defined(CLOUD_SHADOW_ACTIVE)
    return visibility * CloudShadowTransmittance(ViewToWorldSpace(view_pos));
#else
    return visibility;
#endif
}

float SampleForwardShadowPCF(vec3 shadow_proj, vec3 view_pos) {
#if defined(WORLD_NETHER)
    return 0.0;
#else
    return ApplyForwardCloudShadow(texture(shadowtex1, shadow_proj), view_pos);
#endif
}

float SampleForwardShadowBspline(vec3 shadow_proj, vec3 view_pos) {
#if defined(WORLD_NETHER)
    return 0.0;
#else
    return ApplyForwardCloudShadow(Shadow2DFastBspline(shadowtex1, shadow_proj,
        real_shadow_map_resolution, (1.0 / real_shadow_map_resolution)), view_pos);
#endif
}

#endif // LIB_SHADOW_FORWARD_SAMPLING_GLSL
