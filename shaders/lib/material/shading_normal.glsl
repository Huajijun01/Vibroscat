#ifndef LIB_MATERIAL_SHADING_NORMAL_GLSL
#define LIB_MATERIAL_SHADING_NORMAL_GLSL

#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/geometry/coordinates.glsl"

// C1 quadratic knee (slope 1 at the knee, 0 at the floor): ndotv never drops below
// SHADING_NORMAL_MIN_NDOTV, identity outside the knee interval. Inputs are unit vectors, one space.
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
// snaps the geometric normal and the tangent basis to exact axis directions.
const float GBUFFER_DERIVATIVE_ZERO_EPSILON = 1.0 / 255.0;

// View-space geometric normal from the reciprocal-W plane alone; no atlas UV is
// needed, so translucent surfaces can drop the flat normal varying.
vec3 ComputeDerivativeSurfaceNormal(vec2 pixel_position, float reciprocal_w) {
    vec3 view_ray = ReconstructGbufferViewRay(pixel_position);
    vec2 ray_pixel_step = 2.0 * u_render_pixel_size * vec2(gbufferProjectionInverse[0][0], gbufferProjectionInverse[1][1]);
    float plane_x = dFdx(reciprocal_w) / ray_pixel_step.x;
    float plane_y = dFdy(reciprocal_w) / ray_pixel_step.y;
    float plane_z = view_ray.x * plane_x + view_ray.y * plane_y - reciprocal_w;
    return -normalize(vec3(plane_x, plane_y, plane_z));
}

// View-space derivative TBN from the homogeneous surface (1/w, u/w, v/w); columns are
// tangent, bitangent and the reconstructed geometric normal.
mat3 ComputeDerivativeTangentBasis(vec2 pixel_position, float reciprocal_w, vec2 atlas_uv, out vec3 surface_view_pos) {
    vec3 view_ray = ReconstructGbufferViewRay(pixel_position);
    surface_view_pos = view_ray / reciprocal_w;
    vec3 homogeneous_surface = vec3(reciprocal_w, atlas_uv * reciprocal_w);
    vec2 ray_pixel_step = 2.0 * u_render_pixel_size * vec2(gbufferProjectionInverse[0][0], gbufferProjectionInverse[1][1]);
    vec3 plane_x = dFdx(homogeneous_surface) / ray_pixel_step.x;
    vec3 plane_y = dFdy(homogeneous_surface) / ray_pixel_step.y;
    vec3 plane_z = view_ray.x * plane_x + view_ray.y * plane_y - homogeneous_surface;

    vec3 normal_view = -normalize(vec3(plane_x.x, plane_y.x, plane_z.x));
    vec3 u_plane = vec3(plane_x.y, plane_y.y, plane_z.y);
    vec3 v_plane = vec3(plane_x.z, plane_y.z, plane_z.z);
    vec3 tangent_view = normalize(cross(v_plane, normal_view));
    tangent_view *= step(vec3(GBUFFER_DERIVATIVE_ZERO_EPSILON), abs(tangent_view));
    float uv_sign = sign(dot(u_plane, tangent_view));
    tangent_view *= uv_sign;
    vec3 bitangent_view = cross(normal_view, tangent_view) * uv_sign;
    return mat3(tangent_view, bitangent_view, normal_view);
}

#endif // LIB_MATERIAL_SHADING_NORMAL_GLSL
