#ifndef LIB_LIGHTING_VIRTUAL_LAVA_DIFFUSE_GLSL
#define LIB_LIGHTING_VIRTUAL_LAVA_DIFFUSE_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Duration-weighted spatial mean of the vanilla lava_still animation, decoded
// with the exact sRGB EOTF into linear Rec.709. Texture RGB is a color with an
// arbitrary emission scale, not physical radiance.
const vec3 NETHER_VIRTUAL_LAVA_COLOR = vec3(0.661770128, 0.110805415, 0.007526672);

vec3 VirtualLavaDiffuseRadiance() {
#if defined(WORLD_NETHER) && defined(NETHER_VIRTUAL_LAVA_DIFFUSE)
    return NETHER_VIRTUAL_LAVA_COLOR * NETHER_VIRTUAL_LAVA_STRENGTH;
#else
    return vec3(0.0);
#endif
}

// Unoccluded lower-hemisphere irradiance; ambient consumers apply visibility.
vec3 VirtualLavaDiffuseIrradiance(vec3 normal_world) {
    return VirtualLavaDiffuseRadiance() * (PI * 0.5) * (1.0 - normal_world.y);
}

// The lower hemisphere's L0/L1 radiance is L * (0.5 - 0.75 * omega.y).
// Upper-direction visibility can make this truncated-source integral negative.
vec3 VirtualLavaDiffuseVisibleIrradiance(float visible_mass, float direction_moment_y) {
    float visible_lava = max(0.5 * visible_mass - 0.75 * direction_moment_y, 0.0);
    return VirtualLavaDiffuseRadiance() * (PI * visible_lava);
}

#endif // LIB_LIGHTING_VIRTUAL_LAVA_DIFFUSE_GLSL
