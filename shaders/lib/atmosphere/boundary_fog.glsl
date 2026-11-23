#ifndef LIB_ATMOSPHERE_BOUNDARY_FOG_GLSL
#define LIB_ATMOSPHERE_BOUNDARY_FOG_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/coordinates.glsl"
#include "/lib/core/math_scalar.glsl"

#if defined(BOUNDARY_FOG)
float BoundaryFogAmount(vec3 world_pos, vec3 world_dir, float scene_depth, float radius) {
    float boundary_amount = 0.0;
    if (scene_depth < 1.0) {
        float boundary_horizontal = length(world_pos.xz - EyePositionWorldSpace().xz);
        float boundary_ratio = boundary_horizontal / radius;
        float boundary_edge = smoothstep(BOUNDARY_FOG_START, 1.0, boundary_ratio);
        boundary_edge *= boundary_edge;
        boundary_amount = boundary_edge * BOUNDARY_FOG_STRENGTH;
#if defined(DIM_OVERWORLD_OR_END)
        float boundary_up = smoothstep(0.0, 0.15, world_dir.y);
        boundary_amount *= 1.0 - boundary_up * BOUNDARY_FOG_HEIGHT_FADE;
#endif
        boundary_amount = saturate(boundary_amount);
    }
    return boundary_amount;
}
#endif

#endif // LIB_ATMOSPHERE_BOUNDARY_FOG_GLSL
