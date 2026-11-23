#ifndef LIB_MATERIAL_BUILTIN_PBR_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/contract/uniforms.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/material/model.glsl"

// Family indices of the >= 256 ID space: ID = 256 + family*32 + variant
// (block.properties). Plant values 32-63 carry their own fits.
const int MATF_STONE = 0;
const int MATF_EARTH = 1;
const int MATF_GRANULAR = 2;
const int MATF_MASONRY = 3;
const int MATF_SMOOTH_MINERAL = 4;
const int MATF_METAL = 5;
const int MATF_WOOD = 6;
const int MATF_CONSTRUCT = 7;
const int MATF_FABRIC = 8;
const int MATF_CRYSTAL = 9;
const int MATF_SNOW_ICE = 10;
const int MATF_OBSIDIAN = 11;
const int MATF_CORAL = 12;
const int MATF_ORGANIC = 13;
const int MATF_SCULK = 14;
const int MATF_FIRE = 15;

float BuiltinPBRRamp(float s, float lo, float hi) {
    return saturate((s - lo) / (hi - lo));
}

// Rec. 709 weights apply to the gamma-encoded sample; there is no linearization.
float BuiltinPBRLuminance(vec3 albedo_srgb) {
    return dot(albedo_srgb, vec3(0.2126, 0.7152, 0.0722));
}

// Tangent-space normal from one-atlas-texel central differences of the
// gamma-encoded albedo luminance; the tangent basis +Z axis is the geometric
// normal.
vec3 BuiltinPBRColorNormal(vec2 uv) {
    vec2 texel_uv = 1.0 / vec2(atlasSize);
    float luminance_u_minus = BuiltinPBRLuminance(texture(gtexture, uv - vec2(texel_uv.x, 0.0)).rgb);
    float luminance_u_plus = BuiltinPBRLuminance(texture(gtexture, uv + vec2(texel_uv.x, 0.0)).rgb);
    float luminance_v_minus = BuiltinPBRLuminance(texture(gtexture, uv - vec2(0.0, texel_uv.y)).rgb);
    float luminance_v_plus = BuiltinPBRLuminance(texture(gtexture, uv + vec2(0.0, texel_uv.y)).rgb);
    float slope_u = 0.5 * (luminance_u_plus - luminance_u_minus);
    float slope_v = 0.5 * (luminance_v_plus - luminance_v_minus);
    return normalize(vec3(-slope_u, -slope_v, 1.0));
}

// f0_byte floors to byte k at (k + 0.5)/255 under MATERIAL_FORMAT 0 (LabPBR
// dielectric F0 = byte/255); oldPBR has no dielectric selector byte.
float BuiltinDielectricSelector(float f0_byte) {
#if MATERIAL_FORMAT == 0
    return (f0_byte + 0.5) / 255.0;
#else
    return 0.0;
#endif
}

// Fits are albedo-keyed ramps over the measured 26.3 sprite luminance
// envelopes (brighter texels read as smoother finish); selector bytes are
// IOR-derived F0, emission gains follow vanilla light-level tiers. Constants
// and their sources: research/pbr-material-ids/fit-design.md. The dispatch
// decodes fam = (id - 256) >> 5, var = (id - 256) & 31 and walks a tree
// ordered by survival surface frequency (grass > vegetation > wood > stone >
// sand > man-made), so the champion paths finish in 3-4 compares and the
// default fit (ID 0) exits after the range guard.
void ResolveBuiltinTerrainMaterial(int material_id, vec3 albedo_srgb, inout OpaqueMaterial m) {
    float luminance = BuiltinPBRLuminance(albedo_srgb);
    m.perceptual_roughness = 1.0 - 0.35 * BuiltinPBRRamp(luminance, 80.0 / 255.0, 215.0 / 255.0);
    m.specular_selector = BuiltinDielectricSelector(10.0);

    if (material_id < 256) {
        if (material_id >= 32) {
            if (material_id == 41) {
                // Canopy leaves: waxy cuticle sheen riding the direct GGX term only;
                // the envelope stays above the SSR roughness threshold.
                m.perceptual_roughness = mix(0.72, 0.55,
                    BuiltinPBRRamp(luminance, 101.0 / 255.0, 187.0 / 255.0));
            } else if (material_id < 48) {
                m.perceptual_roughness = mix(0.72, 0.58,
                    BuiltinPBRRamp(luminance, 60.0 / 255.0, 185.0 / 255.0));
                if (material_id == 44) {
                    // Glow-vine berries.
                    m.emission = 0.60 * BuiltinPBRRamp(luminance, 110.0 / 255.0, 132.0 / 255.0);
                }
            } else if (material_id < 50) {
                if (material_id == 48) {
                    m.perceptual_roughness = mix(0.78, 0.60,
                        BuiltinPBRRamp(luminance, 77.0 / 255.0, 235.0 / 255.0));
                } else {
                    // Moss and litter: velvet matte, never emissive.
                    m.perceptual_roughness = mix(0.94, 0.80,
                        BuiltinPBRRamp(luminance, 78.0 / 255.0, 143.0 / 255.0));
                }
            } else if (material_id == 58) {
                // Glow lichen keeps the moss velvet plus its L7 emission ramp
                // (only 5.7% of its texels clear the window, by design).
                m.perceptual_roughness = mix(0.94, 0.80,
                    BuiltinPBRRamp(luminance, 78.0 / 255.0, 143.0 / 255.0));
                m.emission = 0.35 * BuiltinPBRRamp(luminance, 140.0 / 255.0, 172.0 / 255.0);
            } else {
                m.perceptual_roughness = mix(0.72, 0.58,
                    BuiltinPBRRamp(luminance, 60.0 / 255.0, 185.0 / 255.0));
                if (material_id == 51) {
                    m.emission = 0.55 * BuiltinPBRRamp(luminance, 150.0 / 255.0, 240.0 / 255.0);
                } else if (material_id == 57) {
                    m.emission = 0.50 * BuiltinPBRRamp(luminance, 150.0 / 255.0, 250.0 / 255.0);
                }
            }
        }
        return;
    }

    int fam = (material_id - 256) >> 5;
    int var = (material_id - 256) & 31;

    if (fam == MATF_EARTH) {
        if (var == 1) {
            // The resolver reads the untinted atlas sample (biome tint rides
            // v_color into albedo only), and vanilla draws the grass overlay as
            // pure grayscale: g-r is exactly 0 on every tinted texel vs
            // -52..-28 on the brown dirt strip (measured 26.3 sprites), so the
            // window below sits in an empty, tint-independent gap. The dirt
            // branch is the EARTH v0 fit verbatim, so grass-side dirt meets dirt
            // blocks exactly; vegetation keeps the waxy ramp, and snow texels
            // saturate its bright end to the SNOW v0 seam.
            float vegetation = BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                -22.0 / 255.0, -10.0 / 255.0);
            float dirt_roughness = mix(1.00, 0.86,
                BuiltinPBRRamp(luminance, 42.0 / 255.0, 158.0 / 255.0));
            float grass_roughness = mix(0.82, 0.55,
                BuiltinPBRRamp(luminance, 124.0 / 255.0, 180.0 / 255.0));
            m.perceptual_roughness = mix(dirt_roughness, grass_roughness, vegetation);
        } else if (var == 0) {
            m.perceptual_roughness = mix(1.00, 0.86,
                BuiltinPBRRamp(luminance, 42.0 / 255.0, 158.0 / 255.0));
        } else if (var == 2) {
            m.perceptual_roughness = mix(0.92, 0.78,
                BuiltinPBRRamp(luminance, 29.0 / 255.0, 142.0 / 255.0));
        } else if (var == 3) {
            m.perceptual_roughness = mix(0.92, 0.80,
                BuiltinPBRRamp(luminance, 47.0 / 255.0, 74.0 / 255.0));
        } else if (var == 4) {
            m.perceptual_roughness = mix(0.78, 0.66,
                BuiltinPBRRamp(luminance, 153.0 / 255.0, 185.0 / 255.0));
        } else {
            m.perceptual_roughness = mix(0.94, 0.82,
                BuiltinPBRRamp(luminance, 43.0 / 255.0, 101.0 / 255.0));
        }
    } else if (fam == MATF_WOOD) {
        if (var == 2) {
            m.perceptual_roughness = mix(0.72, 0.55,
                BuiltinPBRRamp(luminance, 38.0 / 255.0, 252.0 / 255.0));
        } else if (var == 0) {
            m.perceptual_roughness = mix(0.90, 0.74,
                BuiltinPBRRamp(luminance, 30.0 / 255.0, 240.0 / 255.0));
        } else if (var == 4) {
            m.perceptual_roughness = mix(0.76, 0.58,
                BuiltinPBRRamp(luminance, 40.0 / 255.0, 240.0 / 255.0));
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.76, 0.58,
                BuiltinPBRRamp(luminance, 62.0 / 255.0, 162.0 / 255.0));
        } else if (var == 3) {
            m.perceptual_roughness = mix(0.68, 0.52,
                BuiltinPBRRamp(luminance, 96.0 / 255.0, 215.0 / 255.0));
        } else if (var == 5) {
            // Two plateaus: matte logs, smooth emitting fire.
            m.perceptual_roughness = 0.68;
            m.emission = (0.90 - 0.10 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                60.0 / 255.0, 140.0 / 255.0))
                * BuiltinPBRRamp(luminance, 160.0 / 255.0, 240.0 / 255.0);
        } else {
            m.perceptual_roughness = 0.60;
            m.emission = (0.92 - 0.10 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                60.0 / 255.0, 167.0 / 255.0))
                * BuiltinPBRRamp(luminance, 150.0 / 255.0, 248.0 / 255.0);
        }
    } else if (fam < MATF_EARTH) {
        // STONE: matte rock chain first, glow lamps and molten last.
        if (var == 0) {
            m.perceptual_roughness = mix(0.92, 0.68,
                BuiltinPBRRamp(luminance, 20.0 / 255.0, 220.0 / 255.0));
        } else if (var == 2) {
            m.perceptual_roughness = mix(0.88, 0.72,
                BuiltinPBRRamp(luminance, 48.0 / 255.0, 121.0 / 255.0));
        } else if (var >= 4 && var < 6) {
            // Ore veins: mineral speckles stay sub-texel, tracing them shimmers.
            m.perceptual_roughness = var == 4
                ? mix(0.84, 0.66, BuiltinPBRRamp(luminance, 37.0 / 255.0, 245.0 / 255.0))
                : mix(0.86, 0.70, BuiltinPBRRamp(luminance, 37.0 / 255.0, 245.0 / 255.0));
#ifdef ORE_SPECKLE_EMISSION
            // Artistic mineral glint on the chromatic speckles. Both host
            // matrices are neutral (stone chroma 0, deepslate <= 6) so the
            // window never fires on host rock; coal's neutral speckles and
            // nether ores (chromatic netherrack host) sit outside entirely.
            float chroma = max(albedo_srgb.r, max(albedo_srgb.g, albedo_srgb.b))
                - min(albedo_srgb.r, min(albedo_srgb.g, albedo_srgb.b));
            m.emission = 0.35 * BuiltinPBRRamp(chroma, 35.0 / 255.0, 110.0 / 255.0);
#endif
        } else if (var == 7) {
            // Honed finish: satin, out of the SSR band by one byte.
            m.perceptual_roughness = mix(0.68, 0.52,
                BuiltinPBRRamp(luminance, 21.0 / 255.0, 214.0 / 255.0));
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.94, 0.74,
                BuiltinPBRRamp(luminance, 53.0 / 255.0, 181.0 / 255.0));
        } else if (var == 8) {
            m.perceptual_roughness = mix(0.72, 0.55,
                BuiltinPBRRamp(luminance, 75.0 / 255.0, 255.0 / 255.0));
            // L15 lamp: floored so even the dark pores stay emissive.
            m.emission = 0.60 + 0.35 * BuiltinPBRRamp(luminance, 150.0 / 255.0, 240.0 / 255.0);
        } else if (var == 9) {
            // Glassy lamp shell; the one reflective stone. Floored like v8.
            m.perceptual_roughness = mix(0.38, 0.26,
                BuiltinPBRRamp(luminance, 116.0 / 255.0, 234.0 / 255.0));
            m.emission = 0.80 + 0.15 * BuiltinPBRRamp(luminance, 180.0 / 255.0, 234.0 / 255.0);
        } else if (var == 15) {
            // Matte caging; only the lit face's bright texels emit.
            m.perceptual_roughness = mix(0.75, 0.55,
                BuiltinPBRRamp(luminance, 30.0 / 255.0, 221.0 / 255.0));
            m.emission = 0.85 * BuiltinPBRRamp(luminance, 160.0 / 255.0, 215.0 / 255.0);
        } else if (var == 13) {
            m.perceptual_roughness = 0.60;
            m.emission = 0.95 * BuiltinPBRRamp(luminance, 87.0 / 255.0, 180.0 / 255.0);
        } else if (var == 10) {
            m.perceptual_roughness = mix(0.82, 0.55,
                BuiltinPBRRamp(luminance, 31.0 / 255.0, 171.0 / 255.0));
            m.emission = 0.70 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.b,
                12.0 / 255.0, 80.0 / 255.0);
        } else if (var == 3) {
            m.perceptual_roughness = mix(0.86, 0.68,
                BuiltinPBRRamp(luminance, 37.0 / 255.0, 116.0 / 255.0));
        } else if (var == 11) {
            m.perceptual_roughness = mix(0.80, 0.62,
                BuiltinPBRRamp(luminance, 90.0 / 255.0, 200.0 / 255.0));
        } else {
            m.perceptual_roughness = mix(0.90, 0.70,
                BuiltinPBRRamp(luminance, 34.0 / 255.0, 211.0 / 255.0));
        }
    } else if (fam == MATF_GRANULAR) {
        if (var == 0) {
            // Quartz-grain sparkle: the ramp rides the measured sand envelope
            // (p5..p95 = 196..220) so each grain's luminance spreads across
            // matte-to-satin; the floor stays above the SSR threshold, and red
            // sand's iron-oxide-coated grains sit below the window, matte.
            m.perceptual_roughness = mix(1.00, 0.58,
                BuiltinPBRRamp(luminance, 196.0 / 255.0, 220.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(12.0);
        } else if (var == 1) {
            // Bright pebbles glint; the mixed stone keeps the default F0.
            m.perceptual_roughness = mix(0.96, 0.62,
                BuiltinPBRRamp(luminance, 104.0 / 255.0, 174.0 / 255.0));
        } else {
            m.perceptual_roughness = mix(1.00, 0.86,
                BuiltinPBRRamp(luminance, 16.0 / 255.0, 247.0 / 255.0));
        }
    } else if (fam < MATF_WOOD) {
        if (fam == MATF_MASONRY) {
            if (var == 0) {
                m.perceptual_roughness = mix(0.94, 0.80,
                    BuiltinPBRRamp(luminance, 73.0 / 255.0, 152.0 / 255.0));
            } else if (var == 1) {
                m.perceptual_roughness = mix(0.90, 0.76,
                    BuiltinPBRRamp(luminance, 88.0 / 255.0, 154.0 / 255.0));
            } else if (var == 2) {
                m.perceptual_roughness = mix(0.92, 0.78,
                    BuiltinPBRRamp(luminance, 10.0 / 255.0, 43.0 / 255.0));
            } else if (var == 3) {
                m.perceptual_roughness = mix(0.90, 0.76,
                    BuiltinPBRRamp(luminance, 17.0 / 255.0, 76.0 / 255.0));
            } else if (var == 4) {
                m.perceptual_roughness = mix(0.88, 0.74,
                    BuiltinPBRRamp(luminance, 26.0 / 255.0, 110.0 / 255.0));
            } else if (var == 5) {
                m.perceptual_roughness = mix(0.86, 0.70,
                    BuiltinPBRRamp(luminance, 26.0 / 255.0, 88.0 / 255.0));
            } else if (var == 6) {
                m.perceptual_roughness = mix(0.90, 0.76,
                    BuiltinPBRRamp(luminance, 65.0 / 255.0, 142.0 / 255.0));
            } else if (var == 7) {
                m.perceptual_roughness = mix(0.94, 0.82,
                    BuiltinPBRRamp(luminance, 76.0 / 255.0, 139.0 / 255.0));
            } else if (var == 8) {
                m.perceptual_roughness = mix(0.88, 0.74,
                    BuiltinPBRRamp(luminance, 175.0 / 255.0, 233.0 / 255.0));
            } else if (var == 9) {
                m.perceptual_roughness = mix(0.88, 0.74,
                    BuiltinPBRRamp(luminance, 90.0 / 255.0, 138.0 / 255.0));
            } else if (var == 10) {
                m.perceptual_roughness = mix(0.86, 0.70,
                    BuiltinPBRRamp(luminance, 57.0 / 255.0, 194.0 / 255.0));
            } else if (var == 11) {
                m.perceptual_roughness = mix(0.86, 0.72,
                    BuiltinPBRRamp(luminance, 160.0 / 255.0, 242.0 / 255.0));
            } else if (var == 12) {
                // Amber satin.
                m.perceptual_roughness = mix(0.78, 0.60,
                    BuiltinPBRRamp(luminance, 76.0 / 255.0, 171.0 / 255.0));
                m.specular_selector = BuiltinDielectricSelector(12.0);
            } else if (var == 13) {
                m.perceptual_roughness = mix(0.88, 0.72,
                    BuiltinPBRRamp(luminance, 44.0 / 255.0, 114.0 / 255.0));
            } else {
                m.perceptual_roughness = mix(0.88, 0.72,
                    BuiltinPBRRamp(luminance, 116.0 / 255.0, 214.0 / 255.0));
            }
        } else if (fam == MATF_SMOOTH_MINERAL) {
            if (var == 0) {
                // Hue-only sprites: vanilla encodes color, not finish, here.
                m.perceptual_roughness = 0.62;
            } else if (var == 1) {
                m.perceptual_roughness = mix(0.76, 0.68,
                    BuiltinPBRRamp(luminance, 66.0 / 255.0, 188.0 / 255.0));
            } else {
                // Glaze is a true glass coat: the full-SSR common block.
                m.perceptual_roughness = mix(0.30, 0.14,
                    BuiltinPBRRamp(luminance, 57.0 / 255.0, 230.0 / 255.0));
                m.specular_selector = BuiltinDielectricSelector(11.0);
            }
        } else {
            // METAL: clean alloys first, oxidized patina last.
            if (var == 0) {
                m.perceptual_roughness = mix(0.38, 0.30,
                    BuiltinPBRRamp(luminance, 56.0 / 255.0, 242.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 5) {
                m.perceptual_roughness = mix(0.36, 0.26,
                    BuiltinPBRRamp(luminance, 86.0 / 255.0, 149.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 1) {
                m.perceptual_roughness = mix(0.34, 0.22,
                    BuiltinPBRRamp(luminance, 148.0 / 255.0, 250.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 2) {
                m.perceptual_roughness = mix(0.75, 0.55,
                    BuiltinPBRRamp(luminance, 84.0 / 255.0, 242.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 3) {
                m.perceptual_roughness = mix(0.68, 0.52,
                    BuiltinPBRRamp(luminance, 31.0 / 255.0, 88.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 4) {
                m.perceptual_roughness = mix(0.70, 0.55,
                    BuiltinPBRRamp(luminance, 33.0 / 255.0, 72.0 / 255.0));
                m.specular_selector = 1.0;
            } else if (var == 6) {
                // Bimodal patina sprites: patchy coverage keyed on chroma.
                m.perceptual_roughness = mix(0.40, 0.30,
                    BuiltinPBRRamp(luminance, 99.0 / 255.0, 154.0 / 255.0))
                    + 0.22 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                        -10.0 / 255.0, 40.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 7) {
                m.perceptual_roughness = mix(0.42, 0.32,
                    BuiltinPBRRamp(luminance, 104.0 / 255.0, 168.0 / 255.0))
                    + 0.22 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                        0.0 / 255.0, 60.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 9) {
                // Two plateaus: matte cage, smooth flame.
                m.perceptual_roughness = mix(0.55, 0.35,
                    BuiltinPBRRamp(luminance, 140.0 / 255.0, 240.0 / 255.0));
                m.emission = (0.90 - 0.10 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                    80.0 / 255.0, 150.0 / 255.0))
                    * BuiltinPBRRamp(luminance, 150.0 / 255.0, 240.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 10) {
                m.perceptual_roughness = mix(0.55, 0.35,
                    BuiltinPBRRamp(luminance, 140.0 / 255.0, 248.0 / 255.0));
                m.emission = 0.88 * BuiltinPBRRamp(luminance, 150.0 / 255.0, 248.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 11) {
                // Lit copper bulbs: the stage finish plus a glow keyed on the
                // lit art (unlit copper never exceeds luminance 149).
                m.perceptual_roughness = mix(0.36, 0.26,
                    BuiltinPBRRamp(luminance, 86.0 / 255.0, 149.0 / 255.0));
                m.emission = 0.90 * BuiltinPBRRamp(luminance, 165.0 / 255.0, 240.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 12) {
                m.perceptual_roughness = mix(0.40, 0.30,
                    BuiltinPBRRamp(luminance, 99.0 / 255.0, 154.0 / 255.0))
                    + 0.22 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                        -10.0 / 255.0, 40.0 / 255.0);
                m.emission = 0.85 * BuiltinPBRRamp(luminance, 165.0 / 255.0, 225.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 13) {
                m.perceptual_roughness = mix(0.42, 0.32,
                    BuiltinPBRRamp(luminance, 104.0 / 255.0, 168.0 / 255.0))
                    + 0.22 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
                        0.0 / 255.0, 60.0 / 255.0);
                m.emission = 0.75 * BuiltinPBRRamp(luminance, 165.0 / 255.0, 205.0 / 255.0);
                m.specular_selector = 1.0;
            } else if (var == 14) {
                m.perceptual_roughness = mix(0.70, 0.55,
                    BuiltinPBRRamp(luminance, 89.0 / 255.0, 176.0 / 255.0));
                m.emission = 0.60 * BuiltinPBRRamp(luminance, 150.0 / 255.0, 180.0 / 255.0);
                m.specular_selector = BuiltinDielectricSelector(17.0);
            } else {
                // Full verdigris crust: a dielectric mineral, not a metal.
                m.perceptual_roughness = mix(0.70, 0.55,
                    BuiltinPBRRamp(luminance, 89.0 / 255.0, 176.0 / 255.0));
                m.specular_selector = BuiltinDielectricSelector(17.0);
            }
        }
    } else if (fam == MATF_CONSTRUCT) {
        if (var == 0) {
            m.perceptual_roughness = mix(0.80, 0.62,
                BuiltinPBRRamp(luminance, 30.0 / 255.0, 200.0 / 255.0));
            m.emission = 0.80 * BuiltinPBRRamp(luminance, 190.0 / 255.0, 255.0 / 255.0);
        } else if (var == 1) {
            // Charged anchor: the shared charge ID keys emission on core
            // luminance; the charge tiers ride the vanilla block light.
            m.perceptual_roughness = mix(0.80, 0.62,
                BuiltinPBRRamp(luminance, 30.0 / 255.0, 200.0 / 255.0));
            m.emission = 0.90 * BuiltinPBRRamp(luminance, 120.0 / 255.0, 185.0 / 255.0);
        } else {
            m.perceptual_roughness = mix(0.70, 0.50,
                BuiltinPBRRamp(luminance, 32.0 / 255.0, 255.0 / 255.0));
            m.emission = 0.80 * BuiltinPBRRamp(luminance, 140.0 / 255.0, 240.0 / 255.0);
        }
    } else if (fam == MATF_FABRIC) {
        if (var == 0) {
            // Hue-only sprites: wool felt is diffuse.
            m.perceptual_roughness = 0.88;
        } else {
            m.perceptual_roughness = mix(0.94, 0.78,
                BuiltinPBRRamp(luminance, 27.0 / 255.0, 240.0 / 255.0));
        }
    } else if (fam == MATF_CRYSTAL) {
        if (var == 0) {
            // Milky quartz reads as honed stone, not a gem.
            m.perceptual_roughness = mix(0.65, 0.55,
                BuiltinPBRRamp(luminance, 217.0 / 255.0, 239.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(12.0);
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.70, 0.55,
                BuiltinPBRRamp(luminance, 48.0 / 255.0, 93.0 / 255.0));
        } else if (var == 2) {
            m.perceptual_roughness = mix(0.36, 0.22,
                BuiltinPBRRamp(luminance, 150.0 / 255.0, 255.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(44.0);
        } else if (var == 3) {
            m.perceptual_roughness = mix(0.40, 0.26,
                BuiltinPBRRamp(luminance, 55.0 / 255.0, 216.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(12.0);
        } else if (var == 4) {
            m.perceptual_roughness = mix(0.40, 0.26,
                BuiltinPBRRamp(luminance, 83.0 / 255.0, 251.0 / 255.0));
            m.emission = 0.45 * BuiltinPBRRamp(luminance, 200.0 / 255.0, 250.0 / 255.0);
            m.specular_selector = BuiltinDielectricSelector(12.0);
        } else {
            m.perceptual_roughness = mix(0.38, 0.24,
                BuiltinPBRRamp(luminance, 118.0 / 255.0, 216.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(13.0);
        }
    } else if (fam == MATF_SNOW_ICE) {
        // Snow/ice IOR 1.31.
        m.specular_selector = BuiltinDielectricSelector(5.0);
        if (var == 0) {
            // Seam-coupled to the grass fit's satin end: snowy grass tops
            // meet snow blocks without a step.
            m.perceptual_roughness = 0.55;
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.40, 0.28,
                BuiltinPBRRamp(luminance, 153.0 / 255.0, 210.0 / 255.0));
        } else {
            m.perceptual_roughness = mix(0.36, 0.24,
                BuiltinPBRRamp(luminance, 153.0 / 255.0, 197.0 / 255.0));
        }
    } else if (fam == MATF_OBSIDIAN) {
        if (var == 0) {
            m.perceptual_roughness = mix(0.40, 0.30,
                BuiltinPBRRamp(luminance, 0.0 / 255.0, 47.0 / 255.0));
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.40, 0.30,
                BuiltinPBRRamp(luminance, 0.0 / 255.0, 47.0 / 255.0));
            m.emission = 0.24 * BuiltinPBRRamp(albedo_srgb.b - albedo_srgb.g,
                60.0 / 255.0, 170.0 / 255.0);
        } else {
            m.perceptual_roughness = mix(0.70, 0.55,
                BuiltinPBRRamp(luminance, 0.0 / 255.0, 240.0 / 255.0));
            m.emission = 0.45 * BuiltinPBRRamp(luminance, 200.0 / 255.0, 255.0 / 255.0);
        }
    } else if (fam == MATF_CORAL) {
        if (var == 0) {
            m.perceptual_roughness = mix(0.72, 0.55,
                BuiltinPBRRamp(luminance, 47.0 / 255.0, 152.0 / 255.0));
        } else {
            m.perceptual_roughness = mix(0.90, 0.75,
                BuiltinPBRRamp(luminance, 91.0 / 255.0, 161.0 / 255.0));
        }
    } else if (fam == MATF_ORGANIC) {
        if (var == 0) {
            m.perceptual_roughness = mix(0.80, 0.60,
                BuiltinPBRRamp(luminance, 19.0 / 255.0, 205.0 / 255.0));
        } else if (var == 1) {
            m.perceptual_roughness = mix(0.94, 0.82,
                BuiltinPBRRamp(luminance, 112.0 / 255.0, 216.0 / 255.0));
        } else if (var == 2) {
            m.perceptual_roughness = mix(0.68, 0.52,
                BuiltinPBRRamp(luminance, 60.0 / 255.0, 172.0 / 255.0));
        } else if (var == 3) {
            m.perceptual_roughness = mix(0.66, 0.50,
                BuiltinPBRRamp(luminance, 72.0 / 255.0, 241.0 / 255.0));
        } else if (var == 4) {
            // Enamel IOR ~1.6.
            m.perceptual_roughness = mix(0.68, 0.55,
                BuiltinPBRRamp(luminance, 190.0 / 255.0, 229.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(14.0);
        } else if (var == 5) {
            // Beeswax IOR 1.44; lit candle flames.
            m.perceptual_roughness = mix(0.72, 0.55,
                BuiltinPBRRamp(luminance, 65.0 / 255.0, 245.0 / 255.0));
            m.emission = 0.35 * BuiltinPBRRamp(luminance, 200.0 / 255.0, 255.0 / 255.0);
            m.specular_selector = BuiltinDielectricSelector(8.0);
        } else if (var == 6) {
            m.perceptual_roughness = mix(0.86, 0.70,
                BuiltinPBRRamp(luminance, 12.0 / 255.0, 253.0 / 255.0));
        } else if (var == 7) {
            // Jack o'lantern: only the carved face glows (face art starts at
            // luminance 200; the pumpkin body stops at 175).
            m.perceptual_roughness = mix(0.68, 0.52,
                BuiltinPBRRamp(luminance, 73.0 / 255.0, 254.0 / 255.0));
            m.emission = 0.92 * BuiltinPBRRamp(luminance, 190.0 / 255.0, 235.0 / 255.0);
        } else if (var == 9) {
            // Uniform glow bodies (shroomlight, froglights): floored emission
            // keeps every texel of the L15 lamp lit.
            m.perceptual_roughness = mix(0.68, 0.52,
                BuiltinPBRRamp(luminance, 73.0 / 255.0, 254.0 / 255.0));
            m.emission = 0.70 + 0.25 * BuiltinPBRRamp(luminance, 180.0 / 255.0, 250.0 / 255.0);
        } else {
            // Resin is amber: genuinely glossy.
            m.perceptual_roughness = mix(0.40, 0.30,
                BuiltinPBRRamp(luminance, 84.0 / 255.0, 184.0 / 255.0));
            m.specular_selector = BuiltinDielectricSelector(12.0);
        }
    } else if (fam == MATF_SCULK) {
        m.perceptual_roughness = mix(0.86, 0.68,
            BuiltinPBRRamp(luminance, 17.0 / 255.0, 84.0 / 255.0));
        m.emission = 0.20 * BuiltinPBRRamp(albedo_srgb.g - albedo_srgb.r,
            10.0 / 255.0, 40.0 / 255.0);
    } else {
        m.perceptual_roughness = 0.60;
        m.emission = var == 0
            ? 0.95 * BuiltinPBRRamp(luminance, 90.0 / 255.0, 200.0 / 255.0)
            : 0.85 * BuiltinPBRRamp(luminance, 100.0 / 255.0, 220.0 / 255.0);
    }
}

#endif // LIB_MATERIAL_BUILTIN_PBR_GLSL
