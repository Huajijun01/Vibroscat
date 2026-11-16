#ifndef LIB_ATMOSPHERE_END_FRAME_GLSL
#define LIB_ATMOSPHERE_END_FRAME_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

vec3 EndHorizontalLightDirection() {
    vec2 horizontal_light = u_world_light_dir.xz;
    // A zenith source has no horizontal azimuth; use the native shadow Y axis for that frame.
    if (dot(horizontal_light, horizontal_light) == 0.0) horizontal_light = -shadowModelViewInverse[1].xz;
    return normalize(vec3(horizontal_light.x, 0.0, horizontal_light.y));
}

vec3 WorldToEndSkyFrame(vec3 world_dir) {
#if defined(END_ATMOSPHERE)
    vec3 forward_world = EndHorizontalLightDirection();
    vec3 right_world = cross(forward_world, vec3(0.0, 1.0, 0.0));
    return vec3(dot(world_dir, forward_world), world_dir.y, dot(world_dir, right_world));
#else
    return mat3(shadowModelView) * world_dir;
#endif
}

float EndLightElevation() {
    return asin(u_world_light_dir.y);
}

#endif // LIB_ATMOSPHERE_END_FRAME_GLSL
