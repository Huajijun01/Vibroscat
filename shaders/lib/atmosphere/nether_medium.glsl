#ifndef LIB_ATMOSPHERE_NETHER_MEDIUM_GLSL
#define LIB_ATMOSPHERE_NETHER_MEDIUM_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/spaces.glsl"

vec3 NetherEnvironmentTint() {
    vec4 weights = u_nether_biome_weights;
    float wastes_weight = 1.0 - dot(weights, vec4(1.0));
    vec3 color = ToLinear(vec3(0.42, 0.12, 0.08)) * wastes_weight
        + ToLinear(vec3(0.10, 0.34, 0.36)) * weights.x
        + ToLinear(vec3(0.36, 0.035, 0.045)) * weights.y
        + ToLinear(vec3(0.04, 0.25, 0.22)) * weights.z
        + ToLinear(vec3(0.16, 0.14, 0.16)) * weights.w;
    return mix(vec3(1.0), color / Luminance(color), NETHER_BIOME_SATURATION);
}

vec3 NetherEnvironmentRadiance(vec3 direction_world) {
    return NetherEnvironmentTint() * (NETHER_AMBIENT_STRENGTH / PI)
        * (1.0 + 0.3 * direction_world.y);
}

vec3 NetherFogRadiance() {
    return NetherEnvironmentTint() * NETHER_FOG_STRENGTH;
}

// Premultiplied radiance and alpha; the background already owns its full air path.
vec3 ApplyNetherSurfaceFog(vec3 radiance, float alpha, vec3 view_pos) {
    if (isEyeInWater != 0) return radiance;
    float transmittance = exp(-2.302585093 * length(view_pos) / NETHER_FOG_DISTANCE_M);
    float horizontal_m = length((mat3(gbufferModelViewInverse) * view_pos).xz);
    transmittance *= 1.0 - smoothstep(0.8 * far, far, horizontal_m);
    return radiance * transmittance + alpha * NetherFogRadiance() * (1.0 - transmittance);
}

#endif // LIB_ATMOSPHERE_NETHER_MEDIUM_GLSL
