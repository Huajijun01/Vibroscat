#ifndef LIB_MATERIAL_BUILTIN_PBR_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/material/model.glsl"

// Categories carried in bits 11-14 of mc_Entity.x (block.properties).
const int BUILTIN_CAT_METAL = 1;
const int BUILTIN_CAT_GEM = 2;
const int BUILTIN_CAT_POLISHED = 3;
const int BUILTIN_CAT_WOOD = 4;
const int BUILTIN_CAT_ICE = 5;
const int BUILTIN_CAT_OBSIDIAN = 6;
const int BUILTIN_CAT_LIGHT_MAIN = 7;
const int BUILTIN_CAT_LIGHT_SOUL = 8;
const int BUILTIN_CAT_LIGHT_GLOW = 9;
const int BUILTIN_CAT_EMBER = 10;
const int BUILTIN_CAT_SCULK = 11;
const int BUILTIN_CAT_GRASS = 12;

// Semantic byte of the canopy wind row (block.1153): every tree's leaves, and
// only those, so the default-fit path can give them the waxy-cuticle fit.
const int BUILTIN_LEAVES_SEMANTIC = 129;

float BuiltinPBRRamp(float s, float lo, float hi) {
    return saturate((s - lo) / (hi - lo));
}

float BuiltinDielectricSelector() {
#if MATERIAL_FORMAT == 0
    // 10.5/255 floors to byte 10 (F0 0.039), the pack's standard dielectric.
    return 10.5 / 255.0;
#else
    return 0.0;
#endif
}

// Roughness/selector constants are fits over the vanilla sprite luminance
// envelopes measured in research/builtin-pbr-categories; thresholds are sRGB
// bytes expressed as byte / 255. The category dispatch is a binary split over
// BUILTIN_CAT_METAL..BUILTIN_CAT_GRASS: unmapped fragments (category 0) leave
// after the range guard, categorized fragments take at most four compares.
void ResolveBuiltinTerrainMaterial(int material_id, vec3 albedo_srgb, inout OpaqueMaterial m) {
    int category = material_id >> 11;
    float luminance = dot(albedo_srgb, vec3(0.2126, 0.7152, 0.0722));
    m.perceptual_roughness = 1.0 - 0.35 * BuiltinPBRRamp(luminance, 80.0 / 255.0, 215.0 / 255.0);
    m.specular_selector = BuiltinDielectricSelector();

    if (category < BUILTIN_CAT_METAL || category > BUILTIN_CAT_GRASS) {
        // The cuticle sheen rides the direct GGX term only: the envelope stays
        // above OPAQUE_REFLECTION_ROUGHNESS_THRESHOLD, so leaves never enter the
        // SH/SSR environment reflection. Endpoints are oak_leaves lum p5/p95.
        if ((material_id & 255) == BUILTIN_LEAVES_SEMANTIC) {
            m.perceptual_roughness = mix(0.72, 0.55,
                BuiltinPBRRamp(luminance, 101.0 / 255.0, 187.0 / 255.0));
        }
        return;
    }
    if (category <= 6) {
        if (category <= 3) {
            if (category <= 2) {
                if (category == BUILTIN_CAT_METAL) {
                    float patina = BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r, -20.0 / 255.0, 92.0 / 255.0);
                    m.perceptual_roughness = clamp(mix(0.52, 0.32, BuiltinPBRRamp(luminance, 0.0, 240.0 / 255.0)) + 0.45 * patina, 0.30, 0.95);
                    m.specular_selector = 1.0;
                } else {
                    m.perceptual_roughness = mix(0.60, 0.33, BuiltinPBRRamp(luminance, 40.0 / 255.0, 235.0 / 255.0));
                }
            } else {
                m.perceptual_roughness = mix(0.66, 0.46, BuiltinPBRRamp(luminance, 20.0 / 255.0, 140.0 / 255.0));
            }
        } else if (category <= 5) {
            if (category == BUILTIN_CAT_WOOD) {
                m.perceptual_roughness = mix(0.85, 0.62, BuiltinPBRRamp(luminance, 40.0 / 255.0, 200.0 / 255.0));
            } else {
                m.perceptual_roughness = mix(0.52, 0.30, BuiltinPBRRamp(luminance, 150.0 / 255.0, 195.0 / 255.0));
#if MATERIAL_FORMAT == 0
                m.specular_selector = 5.5 / 255.0; // floors to byte 5: Fresnel F0 of IOR 1.31 ice
#else
                m.specular_selector = 0.0;
#endif
            }
        } else {
            m.perceptual_roughness = mix(0.50, 0.38, BuiltinPBRRamp(luminance, 0.0, 45.0 / 255.0));
            m.emission = 0.24 * BuiltinPBRRamp(albedo_srgb.b - albedo_srgb.g, 60.0 / 255.0, 170.0 / 255.0);
        }
    } else if (category <= 9) {
        if (category <= 8) {
            // Emission gains stay below 1.0: the packer's byte 255 means "no emission".
            if (category == BUILTIN_CAT_LIGHT_MAIN) {
                m.emission = 0.95 * BuiltinPBRRamp(luminance, 140.0 / 255.0, 185.0 / 255.0);
            } else {
                m.emission = 0.84 * BuiltinPBRRamp(luminance, 140.0 / 255.0, 185.0 / 255.0);
            }
        } else {
            m.emission = 0.60 * BuiltinPBRRamp(luminance, 110.0 / 255.0, 132.0 / 255.0);
        }
    } else if (category <= 11) {
        if (category == BUILTIN_CAT_EMBER) {
            m.perceptual_roughness = mix(0.82, 0.55, BuiltinPBRRamp(luminance, 40.0 / 255.0, 150.0 / 255.0));
            m.emission = 0.70 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.b, 12.0 / 255.0, 80.0 / 255.0);
        } else {
            m.emission = 0.20 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r, 10.0 / 255.0, 40.0 / 255.0);
        }
    } else {
        // Non-snowy grass blocks and dirt share this fit so the side-face dirt
        // meets dirt blocks without a seam. The grass ramp is the measured
        // grass_block_top envelope; the additive matte lift returns the darker
        // dirt texels (lum 66..124) to a rough floor before the ramp starts.
        float grass_ramp = BuiltinPBRRamp(luminance, 124.0 / 255.0, 180.0 / 255.0);
        float dirt_matte = 1.0 - BuiltinPBRRamp(luminance, 66.0 / 255.0, 124.0 / 255.0);
        m.perceptual_roughness = mix(0.82, 0.60, grass_ramp) + 0.18 * dirt_matte;
    }
}

#endif // LIB_MATERIAL_BUILTIN_PBR_GLSL
