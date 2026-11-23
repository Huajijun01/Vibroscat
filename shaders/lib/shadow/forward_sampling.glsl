#ifndef LIB_SHADOW_FORWARD_SAMPLING_GLSL
#define LIB_SHADOW_FORWARD_SAMPLING_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/cloud/shadow.glsl"

// Only dimensions with a shadow pass compile these; the Nether has none.
#if defined(DIM_OVERWORLD_OR_END)
float ApplyForwardCloudShadow(float visibility, vec3 view_pos) {
#if defined(CLOUD_SHADOW_ACTIVE)
    return visibility * CloudShadowTransmittance(ViewToWorldSpace(view_pos));
#else
    return visibility;
#endif
}

float SampleForwardShadowPCF(vec3 shadow_proj, vec3 view_pos) {
    return ApplyForwardCloudShadow(textureLod(shadowtex1, shadow_proj, 0.0), view_pos);
}
#endif

#endif // LIB_SHADOW_FORWARD_SAMPLING_GLSL
