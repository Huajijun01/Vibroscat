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

const float NETHER_ENVIRONMENT_VERTICAL_SLOPE = 0.3;

// Duration-weighted spatial mean of the vanilla lava_still animation, decoded
// with the exact sRGB EOTF into linear Rec.709. Texture RGB is a color with an
// arbitrary emission scale, not physical radiance.
const vec3 NETHER_VIRTUAL_LAVA_COLOR = vec3(0.661770128, 0.110805415, 0.007526672);

vec3 NetherEnvironmentBaseRadiance() {
    return NetherEnvironmentTint() * (NETHER_AMBIENT_STRENGTH / PI);
}

vec3 NetherEnvironmentRadiance(vec3 direction_world) {
    return NetherEnvironmentBaseRadiance()
        * (1.0 + NETHER_ENVIRONMENT_VERTICAL_SLOPE * direction_world.y);
}

vec3 NetherFogRadiance() {
    return NetherEnvironmentTint() * NETHER_FOG_STRENGTH;
}

float NetherFogTransmittance(vec3 view_pos) {
    return exp(-2.302585093 * length(view_pos) / NETHER_FOG_DISTANCE_M);
}

vec3 ApplyNetherFog(vec3 radiance, vec3 view_pos, out float transmittance) {
    transmittance = NetherFogTransmittance(view_pos);
    return radiance * transmittance + NetherFogRadiance() * (1.0 - transmittance);
}

#endif // LIB_ATMOSPHERE_NETHER_MEDIUM_GLSL
