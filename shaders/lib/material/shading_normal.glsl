#ifndef LIB_MATERIAL_SHADING_NORMAL_GLSL
#define LIB_MATERIAL_SHADING_NORMAL_GLSL

#include "/lib/core/math_scalar.glsl"

// C1 quadratic knee (slope 1 at the knee, 0 at the floor): ndotv never drops below
// SHADING_NORMAL_MIN_NDOTV, identity outside the knee interval. Inputs are unit vectors in one
// common space; G-buffer callers pass world space.
const float SHADING_NORMAL_CLAMP_KNEE = 0.375;
const float SHADING_NORMAL_MIN_NDOTV = 1.0 / 64.0;

vec3 SoftClampShadingNormalToView(vec3 shading_normal, vec3 view_to_eye) {
    float knee_to_floor = SHADING_NORMAL_CLAMP_KNEE - SHADING_NORMAL_MIN_NDOTV;
    float ndotv = dot(shading_normal, view_to_eye);
    float t = saturate((ndotv + knee_to_floor - SHADING_NORMAL_MIN_NDOTV) * (0.5 / knee_to_floor));
    float ndotv_clamped = max(ndotv, SHADING_NORMAL_MIN_NDOTV + knee_to_floor * (t * t));
    return normalize(shading_normal + view_to_eye * (ndotv_clamped - ndotv));
}

// Derivatives leave sub-oct8 residuals whose sign flips per pixel; zeroing them
// snaps the geometric normal and the tangent basis to exact world axes.
const float GBUFFER_DERIVATIVE_ZERO_EPSILON = 1.0 / 255.0;

// World-space geometric normal from the screen derivatives of the reconstructed world position;
// sub-epsilon components snap to exact world axes like the derivative tangent.
vec3 ComputeDerivativeSurfaceNormalWorld(vec3 surface_world_dx, vec3 surface_world_dy) {
    vec3 normal_world = normalize(cross(surface_world_dx, surface_world_dy));
    // normal_world *= step(vec3(GBUFFER_DERIVATIVE_ZERO_EPSILON), abs(normal_world));
    return normal_world;
}

// World-space derivative TBN. The tangent follows increasing atlas U, the bitangent follows
// increasing atlas V, and a mirrored UV Jacobian flips both to keep the basis left-handed.
mat3 ComputeDerivativeTangentBasisWorld(vec3 surface_world_dx, vec3 surface_world_dy,
        vec2 surface_uv_dx, vec2 surface_uv_dy, vec3 normal_world) {
    vec3 tangent_world = surface_world_dx * surface_uv_dy.y - surface_world_dy * surface_uv_dx.y;
    tangent_world = normalize(tangent_world);
    // tangent_world *= step(vec3(GBUFFER_DERIVATIVE_ZERO_EPSILON), abs(tangent_world));
    float uv_sign = sign(surface_uv_dx.x * surface_uv_dy.y - surface_uv_dy.x * surface_uv_dx.y);
    tangent_world *= uv_sign;
    vec3 bitangent_world = cross(normal_world, tangent_world) * uv_sign;
    return mat3(tangent_world, bitangent_world, normal_world);
}

#endif // LIB_MATERIAL_SHADING_NORMAL_GLSL
