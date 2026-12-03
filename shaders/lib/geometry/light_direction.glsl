#ifndef LIB_GEOMETRY_LIGHT_DIRECTION_GLSL
#define LIB_GEOMETRY_LIGHT_DIRECTION_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"

#if defined(WORLD_END)
// Fixed End light basis; row 2 of END_SHADOW_ROT is the toward-light direction.
const vec3 END_LIGHT_DIR = normalize(vec3(0.25, 0.41, -0.88));
#endif // defined(WORLD_END)

// The End replaces the host-driven light direction with the fixed pack basis;
// every other dimension reads the shader.properties uniforms.
vec3 WorldLightDir() {
#if defined(WORLD_END)
    return END_LIGHT_DIR;
#else
    return u_world_light_dir;
#endif // defined(WORLD_END)
}

vec3 ViewLightDir() {
#if defined(WORLD_END)
    return mat3(gbufferModelView) * END_LIGHT_DIR;
#else
    return u_view_light_dir;
#endif // defined(WORLD_END)
}

// Toward-light direction in shadow-view space; the End shadow basis is rebuilt on the
// fixed light, so its key is the basis +Z axis rather than the host-driven uniform.
vec3 ShadowLightDir() {
#if defined(WORLD_END)
    return vec3(0.0, 0.0, 1.0);
#else
    return u_shadow_light_dir;
#endif // defined(WORLD_END)
}

// Apparent angular radius in radians of the shadow-casting disc.
float LightDiscRadius() {
#if defined(WORLD_END)
    return SHADOW_SUN_ANGULAR_RADIUS;
#else
    return u_light_disc_radius;
#endif // defined(WORLD_END)
}

#endif // LIB_GEOMETRY_LIGHT_DIRECTION_GLSL
