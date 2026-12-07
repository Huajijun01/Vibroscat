#ifndef LIB_LIGHTING_LIGHTS_HELD_ITEM_LIGHT_GLSL
#define LIB_LIGHTING_LIGHTS_HELD_ITEM_LIGHT_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/geometry/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"

#if defined(HELD_ITEM_LIGHT)
// Eye-coincident point light: the eye is the emitter, so the Lambert cosine is
// taken against the direction to the eye. Inverse-square falloff with a unity
// near-field floor, k = 128 / R^2, and a 0.5%-to-zero remap that ends the tail
// at 1.25 R; no shadow or occlusion term.
float HeldItemLightFalloff(float held_distance_m) {
    float held_falloff = 1.0 / (128.0 * held_distance_m * held_distance_m / (u_held_light_radius_m * u_held_light_radius_m) + 1.0);
    return saturate((held_falloff - 0.005) / 0.995);
}

// normal_world is unit; surface_world_pos is camera-relative world space.
vec3 HeldItemLight(vec3 normal_world, vec3 surface_world_pos) {
    vec3 held_to_eye_world = EyePositionWorldSpace() - surface_world_pos;
    float held_distance_m = length(held_to_eye_world);
    float held_ndotl = saturate(dot(normal_world, held_to_eye_world / held_distance_m));
    return u_held_light_color * (held_ndotl * HeldItemLightFalloff(held_distance_m));
}

// Particle billboards have no meaningful normal: the light uses NoL = 1.
vec3 HeldItemLightParticles(vec3 surface_world_pos) {
    vec3 held_to_eye_world = EyePositionWorldSpace() - surface_world_pos;
    return u_held_light_color * HeldItemLightFalloff(length(held_to_eye_world));
}
#endif // defined(HELD_ITEM_LIGHT)

#endif // LIB_LIGHTING_LIGHTS_HELD_ITEM_LIGHT_GLSL
