#ifndef LIB_LIGHTING_LIGHTMAP_GLSL
#define LIB_LIGHTING_LIGHTMAP_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"

// Input: vanilla lightmap components in 0..1. Consumed via colortex4.zw
// (deferred) and v_texcoord.zw (forward translucent).

float BlockLightFalloff(float lm_block) {
    float d = (1.0 - lm_block) * 15.0 + 1.0;
    return 1.0 / (d * d);
}

float BlockLightFromLm(float lm_block) {
    // Vanilla LightTexture falloff: brightness = (x / (4 - 3x))^2, 1.0 at level 15.
    float brightness = lm_block / (4.0 - 3.0 * lm_block);
    return brightness * brightness;
}

float SkyLightFromLm(float lm_sky) {
#if defined(WORLD_NETHER)
    return 1.0;
#else
    float k = lm_sky * lm_sky;
    return k * k;
#endif
}

// Direct-sunlight cave gate: the smoothstep band spans one light unit (1/15 of
// stored lmcoord), so sky-light level 0 loses the sun and level 1 and above
// keep it untouched. Overworld only.
float SunlightLeakGate(float lm_sky) {
#if defined(UNDERGROUND_LEAK_FIX) && defined(WORLD_OVERWORLD)
    return smoothstep(0.0, 1.0 / 15.0, lm_sky);
#else
    return 1.0;
#endif
}

#endif // LIB_LIGHTING_LIGHTMAP_GLSL
