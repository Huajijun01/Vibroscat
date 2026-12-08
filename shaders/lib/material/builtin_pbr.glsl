#ifndef LIB_MATERIAL_BUILTIN_PBR_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_GLSL

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"

#if defined(BUILTIN_PBR_ACTIVE)

const int MATERIAL_GRASS_TUFT = 32;
const int MATERIAL_SEAGRASS = 33;
const int MATERIAL_TALL_GRASS = 34;
const int MATERIAL_DEAD_HERB = 36;
const int MATERIAL_DRY_GRASS = 37;
const int MATERIAL_CROP = 38;
const int MATERIAL_FLOWER = 39;
const int MATERIAL_SAPLING = 40;
const int MATERIAL_CANOPY_LEAF = 41;
const int MATERIAL_VINE = 42;
const int MATERIAL_CLIMBING_PLANT = 43;
const int MATERIAL_GLOW_BERRIES = 44;
const int MATERIAL_GROUND_BLOOM = 45;
const int MATERIAL_FUNGUS = 46;
const int MATERIAL_DROPLEAF = 47;
const int MATERIAL_STALK = 48;
const int MATERIAL_MOSS = 49;
const int MATERIAL_COBWEB = 50;
const int MATERIAL_SEA_PICKLE = 51;
const int MATERIAL_PITCHER_CROP = 53;
const int MATERIAL_TALL_BLOOM = 55;
const int MATERIAL_OPEN_EYEBLOSSOM = 57;
const int MATERIAL_GLOW_LICHEN = 58;
const int MATERIAL_FIREFLY_BUSH = 59;
const int MATERIAL_WATERLOGGED_PICKLE = 60;
const int MATERIAL_THIN_MOSS = 61;
const int MATERIAL_NETHER_WART = 62;
const int MATERIAL_SHELF_FUNGUS = 63;
const int MATERIAL_VEGETATED_SOIL = 64;
const int MATERIAL_DIRT = 65;
const int MATERIAL_COPPER = 66;
const int MATERIAL_DETECTOR_RAIL_OFF = 67;
const int MATERIAL_DIAMOND = 68;
const int MATERIAL_EGG = 69;
const int MATERIAL_EMERALD = 70;
const int MATERIAL_END_STONE = 71;
const int MATERIAL_EXPOSED_COPPER = 72;
const int MATERIAL_GLAZED_TERRACOTTA = 73;
const int MATERIAL_SMOOTH_METAL = 74;
const int MATERIAL_IRON = 75;
const int MATERIAL_LIGHTNING_ROD_POWERED = 76;
const int MATERIAL_NETHERITE = 77;
const int MATERIAL_QUARTZ = 78;
const int MATERIAL_RAW_METAL = 79;
const int MATERIAL_REDSTONE_BLOCK = 80;
const int MATERIAL_REDSTONE_ORE = 81;
const int MATERIAL_REDSTONE_TORCH_LIT = 82;
const int MATERIAL_RESIN = 83;
const int MATERIAL_RESIN_BRICK = 84;
const int MATERIAL_SNOW = 85;
const int MATERIAL_SPONGE = 86;
const int MATERIAL_WEATHERED_COPPER = 87;
const int MATERIAL_WETTABLE_MATTE24_F10 = 88;
const int MATERIAL_WETTABLE_MATTE28_F10 = 89;
const int MATERIAL_WETTABLE_MATTE36_F10 = 90;
const int MATERIAL_WETTABLE_MATTE40_F10 = 91;
const int MATERIAL_WETTABLE_MATTE52_F10 = 92;
const int MATERIAL_WETTABLE_MATTE60_F10 = 93;
const int MATERIAL_WETTABLE_MATTE64_F10 = 94;
const int MATERIAL_WETTABLE_MATTE68_F10 = 95;
const int MATERIAL_WETTABLE_MATTE72_F10 = 96;
const int MATERIAL_WETTABLE_MATTE72_F17 = 97;
const int MATERIAL_WETTABLE_MATTE76_F10 = 98;
const int MATERIAL_WETTABLE_MATTE80_F10 = 99;
const int MATERIAL_WETTABLE_MATTE84_F10 = 100;
const int MATERIAL_WETTABLE_MATTE88_F10 = 101;
const int MATERIAL_BEACON = 102;
const int MATERIAL_LAPIS_ORE = 103;
const int MATERIAL_COPPER_BULB_OFF = 104;
const int MATERIAL_COPPER_ORE = 105;
const int MATERIAL_CRYING_OBSIDIAN = 106;
const int MATERIAL_DIAMOND_ORE = 107;
const int MATERIAL_EMERALD_ORE = 108;
const int MATERIAL_END_ROD = 109;
const int MATERIAL_EXPOSED_COPPER_BULB_OFF = 110;
const int MATERIAL_FILLED_CAULDRON = 111;
const int MATERIAL_FURNACE_LIT = 112;
const int MATERIAL_GILDED_BLACKSTONE = 113;
const int MATERIAL_GOLD_ORE = 114;
const int MATERIAL_IRON_ORE = 115;
const int MATERIAL_LAVA_CAULDRON = 116;
const int MATERIAL_NETHER_GOLD_ORE = 117;
const int MATERIAL_NETHER_QUARTZ_ORE = 118;
const int MATERIAL_POTTED_OPEN_EYEBLOSSOM = 119;
const int MATERIAL_POWERED_RAIL_OFF = 120;
const int MATERIAL_RAIL = 121;
const int MATERIAL_RAIL_POWERED = 122;
const int MATERIAL_REDSTONE_ORE_LIT = 123;
const int MATERIAL_WEATHERED_COPPER_BULB_OFF = 124;
const int MATERIAL_AMETHYST = 125;
const int MATERIAL_AMETHYST_BUD = 126;
const int MATERIAL_BLUE_ICE = 127;
const int MATERIAL_CAMPFIRE_OFF = 128;
const int MATERIAL_CANDLE_CAKE = 129;
const int MATERIAL_DARK_ARCANE = 130;
const int MATERIAL_DRY_MATTE44_F10 = 131;
const int MATERIAL_FIRE = 132;
const int MATERIAL_GLOW_BODY = 133;
const int MATERIAL_GLOWSTONE = 134;
const int MATERIAL_HONEYCOMB = 135;
const int MATERIAL_LAVA = 136;
const int MATERIAL_PACKED_ICE = 137;
const int MATERIAL_SCULK = 138;
const int MATERIAL_SEA_LANTERN = 139;
const int MATERIAL_SMOKER_OFF = 140;
const int MATERIAL_WAX = 141;
const int MATERIAL_CALIBRATED_SCULK = 142;
const int MATERIAL_CAMPFIRE_LIT = 144;
const int MATERIAL_COPPER_BULB_LIT = 145;
const int MATERIAL_COPPER_LANTERN = 146;
const int MATERIAL_COPPER_TORCH = 147;
const int MATERIAL_ENCHANTING_TABLE = 148;
const int MATERIAL_EXPOSED_COPPER_BULB_LIT = 149;
const int MATERIAL_JACK_O_LANTERN = 150;
const int MATERIAL_LANTERN = 151;
const int MATERIAL_MAGMA = 152;
const int MATERIAL_OXIDIZED_COPPER_BULB_LIT = 153;
const int MATERIAL_REDSTONE_LAMP_LIT = 154;
const int MATERIAL_SMOKER_LIT = 156;
const int MATERIAL_SOUL_CAMPFIRE_LIT = 157;
const int MATERIAL_STONECUTTER = 158;
const int MATERIAL_TORCH = 159;
const int MATERIAL_WEATHERED_COPPER_BULB_LIT = 162;

float BuiltinDielectricSelector(float f0_byte) {
#if MATERIAL_FORMAT == 0
    return (f0_byte + 0.5) / 255.0;
#else
    return 0.0;
#endif // MATERIAL_FORMAT == 0
}

float BuiltinDirtRoughness(float luma) {
    return mix(1.0, 0.86, LinearRemap(luma, 42.0 / 255.0, 158.0 / 255.0));
}

float BuiltinGrassSoilRoughness(vec3 albedo_srgb) {
    float luma = Rec709Luminance(albedo_srgb);
    // Untinted grass is neutral and the brown soil has lower green than red.
    float vegetation = LinearRemap(albedo_srgb.g - albedo_srgb.r, -22.0 / 255.0, -10.0 / 255.0);
    float grass_roughness = mix(0.82, 0.55, LinearRemap(luma, 124.0 / 255.0, 180.0 / 255.0));
    return mix(BuiltinDirtRoughness(luma), grass_roughness, vegetation);
}

float BuiltinGrassRoughness(vec3 albedo_srgb) {
    return mix(0.72, 0.58, LinearRemap(Rec709Luminance(albedo_srgb), 60.0 / 255.0, 185.0 / 255.0));
}

// Unfiltered byte-color masks use the current atlas frame at native resolution.
vec3 BuiltinAtlasRGB(sampler2D atlas, vec2 atlas_uv) {
    ivec2 texel = ivec2(atlas_uv * vec2(textureSize(atlas, 0)));
    return texelFetch(atlas, texel, 0).rgb * 255.0;
}

vec4 ResolveBuiltinLowPlantMaterial(int material_id, vec3 albedo_srgb) {
    if (material_id < MATERIAL_SEAGRASS) {
        if (material_id < MATERIAL_GRASS_TUFT) {
            return vec4(1.0 - 0.35 * LinearRemap(Rec709Luminance(albedo_srgb), 80.0 / 255.0, 215.0 / 255.0), BuiltinDielectricSelector(10.0), 0.0, 0.0);
        }
        return vec4(BuiltinGrassRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 147.0);
    }
    if (material_id < MATERIAL_TALL_GRASS) {
        return vec4(BuiltinGrassRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 132.0);
    }
    return vec4(BuiltinGrassRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 149.0);
}

vec4 ResolveBuiltinPlantMaterial(int material_id, vec3 albedo_srgb, sampler2D atlas, vec2 atlas_uv) {
    if (material_id < MATERIAL_VINE) {
#if defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
        if (material_id == MATERIAL_CANOPY_LEAF) {
            return vec4(0.74, BuiltinDielectricSelector(9.0), 0.0, 147.0);
        }
#endif // defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
        if (material_id < MATERIAL_CROP) {
            if (material_id < MATERIAL_DRY_GRASS) {
                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
            } else {
                return vec4(BuiltinGrassRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 92.0);
            }
        } else {
            if (material_id < MATERIAL_FLOWER) {
                return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 143.0);
            } else {
                if (material_id < MATERIAL_SAPLING) {
                    return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 145.0);
                } else {
                    return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 133.0);
                }
            }
        }
    }
    if (material_id < MATERIAL_SEA_PICKLE) {
        if (material_id < MATERIAL_FUNGUS) {
            if (material_id < MATERIAL_GLOW_BERRIES) {
                if (material_id < MATERIAL_CLIMBING_PLANT) {
                    return vec4(0.66, BuiltinDielectricSelector(10.0), 0.0, 154.0);
                } else {
                    return vec4(0.79, BuiltinDielectricSelector(10.0), 0.0, 145.0);
                }
            } else {
                if (material_id < MATERIAL_GROUND_BLOOM) {
                    vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                    float emission = rgb.r >= 138.0 ? 0.6 : 0.0;
                    return vec4(0.81, BuiltinDielectricSelector(10.0), emission, 145.0);
                } else {
                    return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 139.0);
                }
            }
        } else {
            if (material_id < MATERIAL_STALK) {
                if (material_id < MATERIAL_DROPLEAF) {
                    return vec4(0.43, BuiltinDielectricSelector(10.0), 0.0, 84.0);
                } else {
                    return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 133.0);
                }
            } else {
                if (material_id < MATERIAL_MOSS) {
                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id < MATERIAL_COBWEB) {
                        return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        return vec4(0.76, BuiltinDielectricSelector(10.0), 0.0, 69.0);
                    }
                }
            }
        }
    } else {
        if (material_id < MATERIAL_FIREFLY_BUSH) {
            if (material_id < MATERIAL_TALL_BLOOM) {
                if (material_id < MATERIAL_PITCHER_CROP) {
                    return vec4(0.76, BuiltinDielectricSelector(10.0), 0.0, 84.0);
                } else {
                    return vec4(0.81, BuiltinDielectricSelector(10.0), 0.0, 137.0);
                }
            } else {
                if (material_id < MATERIAL_OPEN_EYEBLOSSOM) {
                    return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 145.0);
                } else {
                    if (material_id < MATERIAL_GLOW_LICHEN) {
                        vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                        float emission = rgb.r - rgb.g >= 45.5 ? 0.5 : 0.0;
                        return vec4(0.86, BuiltinDielectricSelector(10.0), emission, 143.0);
                    } else {
                        float luma = Rec709Luminance(albedo_srgb) * 255.0;
                        return vec4(0.61, BuiltinDielectricSelector(10.0), mix(0.22, 0.36, LinearRemap(luma, 110.0, 172.0)), 132.0);
                    }
                }
            }
        } else {
            if (material_id < MATERIAL_THIN_MOSS) {
                if (material_id < MATERIAL_WATERLOGGED_PICKLE) {
                    vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                    float emission = rgb.g >= 128.0 ? 0.42 : 0.0;
                    return vec4(0.81, BuiltinDielectricSelector(10.0), emission, 132.0);
                } else {
                    return vec4(0.76, BuiltinDielectricSelector(10.0), 0.0, 84.0);
                }
            } else {
                if (material_id < MATERIAL_NETHER_WART) {
                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 135.0);
                } else {
                    if (material_id < MATERIAL_SHELF_FUNGUS) {
                        return vec4(0.73, BuiltinDielectricSelector(10.0), 0.0, 141.0);
                    } else {
                        return vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                }
            }
        }
    }
}

vec4 ResolveBuiltinTerrainMaterial(int material_id, vec3 albedo_srgb, sampler2D atlas, vec2 atlas_uv) {
#if !defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    if (material_id == MATERIAL_VEGETATED_SOIL) {
        return vec4(BuiltinGrassSoilRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 0.0);
    }
#endif // !defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
#if !defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
    if (material_id == MATERIAL_CANOPY_LEAF) {
        return vec4(0.74, BuiltinDielectricSelector(9.0), 0.0, 147.0);
    }
#endif // !defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)

#if defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
    if (material_id < MATERIAL_COPPER) {
        if (material_id < MATERIAL_VEGETATED_SOIL) {
            if (material_id < MATERIAL_DEAD_HERB) {
                return ResolveBuiltinLowPlantMaterial(material_id, albedo_srgb);
            }
            return ResolveBuiltinPlantMaterial(material_id, albedo_srgb, atlas, atlas_uv);
        }
        return vec4(BuiltinDirtRoughness(Rec709Luminance(albedo_srgb)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
    }
#elif defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    if (material_id < MATERIAL_DEAD_HERB) {
        return ResolveBuiltinLowPlantMaterial(material_id, albedo_srgb);
    }
    if (material_id < MATERIAL_VEGETATED_SOIL) {
        return ResolveBuiltinPlantMaterial(material_id, albedo_srgb, atlas, atlas_uv);
    }
#else
    if (material_id < MATERIAL_VEGETATED_SOIL) {
        if (material_id < MATERIAL_DEAD_HERB) {
            return ResolveBuiltinLowPlantMaterial(material_id, albedo_srgb);
        }
        return ResolveBuiltinPlantMaterial(material_id, albedo_srgb, atlas, atlas_uv);
    }
#endif // defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)

    if (material_id < MATERIAL_BEACON) {
        if (material_id < MATERIAL_WETTABLE_MATTE64_F10) {
#if !defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
            if (material_id < MATERIAL_COPPER) {
#if defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
                if (material_id < MATERIAL_DIRT) {
                    return vec4(BuiltinGrassSoilRoughness(albedo_srgb), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
#endif // defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
                return vec4(BuiltinDirtRoughness(Rec709Luminance(albedo_srgb)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
            }
#endif // !defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
            if (material_id < MATERIAL_REDSTONE_BLOCK) {
                if (material_id < MATERIAL_GLAZED_TERRACOTTA) {
                    if (material_id < MATERIAL_EGG) {
                        if (material_id < MATERIAL_DETECTOR_RAIL_OFF) {
                            return vec4(0.14, 1.0, 0.0, 0.0);
                        } else {
                            if (material_id < MATERIAL_DIAMOND) {
                                return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                return vec4(0.12, BuiltinDielectricSelector(44.0), 0.0, 95.0);
                            }
                        }
                    } else {
                        if (material_id < MATERIAL_END_STONE) {
                            if (material_id < MATERIAL_EMERALD) {
                                return vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 92.0);
                            } else {
                                return vec4(0.12, BuiltinDielectricSelector(44.0), 0.0, 95.0);
                            }
                        } else {
                            if (material_id < MATERIAL_EXPOSED_COPPER) {
                                return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                return vec4(0.33, 1.0, 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id < MATERIAL_LIGHTNING_ROD_POWERED) {
                        if (material_id < MATERIAL_SMOOTH_METAL) {
                            return vec4(0.23, BuiltinDielectricSelector(11.0), 0.0, 0.0);
                        } else {
                            if (material_id < MATERIAL_IRON) {
                                return vec4(0.22, 1.0, 0.0, 0.0);
                            } else {
                                return vec4(0.58, 1.0, 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id < MATERIAL_QUARTZ) {
                            if (material_id < MATERIAL_NETHERITE) {
                                return vec4(0.98, 1.0, 0.90, 0.0);
                            } else {
                                return vec4(0.29, 1.0, 0.0, 0.0);
                            }
                        } else {
                            if (material_id < MATERIAL_RAW_METAL) {
                                return vec4(0.12, BuiltinDielectricSelector(9.0), 0.0, 84.0);
                            } else {
                                return vec4(0.61, 1.0, 0.0, 0.0);
                            }
                        }
                    }
                }
            } else {
                if (material_id < MATERIAL_WEATHERED_COPPER) {
                    if (material_id < MATERIAL_RESIN) {
                        if (material_id < MATERIAL_REDSTONE_ORE) {
                            return vec4(0.16, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        } else {
                            if (material_id < MATERIAL_REDSTONE_TORCH_LIT) {
#ifdef ORE_SPECKLE_EMISSION
                                vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float emission = rgb.r - rgb.g >= 81.0 ? 0.4 : 0.0;
                                return vec4(0.67, BuiltinDielectricSelector(10.0), emission, 0.0);
#else
                                return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                            } else {
                                return vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id < MATERIAL_SNOW) {
                            if (material_id < MATERIAL_RESIN_BRICK) {
                                return vec4(0.29, BuiltinDielectricSelector(11.0), 0.0, 99.0);
                            } else {
                                return vec4(0.22, BuiltinDielectricSelector(11.0), 0.0, 92.0);
                            }
                        } else {
                            if (material_id < MATERIAL_SPONGE) {
                                return vec4(0.55, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                            } else {
                                return vec4(0.98, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id < MATERIAL_WETTABLE_MATTE36_F10) {
                        if (material_id < MATERIAL_WETTABLE_MATTE24_F10) {
                            return vec4(0.53, 1.0, 0.0, 0.0);
                        } else {
                            if (material_id < MATERIAL_WETTABLE_MATTE28_F10) {
                                return vec4(0.24, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                return vec4(0.28, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id < MATERIAL_WETTABLE_MATTE52_F10) {
                            if (material_id < MATERIAL_WETTABLE_MATTE40_F10) {
                                return vec4(0.36, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                return vec4(0.4, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id < MATERIAL_WETTABLE_MATTE60_F10) {
                                return vec4(0.52, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                }
            }
        }
        if (material_id < MATERIAL_WETTABLE_MATTE68_F10) {
            return vec4(0.64, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        }
        if (material_id < MATERIAL_WETTABLE_MATTE88_F10) {
            if (material_id < MATERIAL_WETTABLE_MATTE76_F10) {
                if (material_id < MATERIAL_WETTABLE_MATTE72_F10) {
                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id < MATERIAL_WETTABLE_MATTE72_F17) {
                        return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        return vec4(0.72, BuiltinDielectricSelector(17.0), 0.0, 0.0);
                    }
                }
            } else {
                if (material_id < MATERIAL_WETTABLE_MATTE80_F10) {
                    return vec4(0.76, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id < MATERIAL_WETTABLE_MATTE84_F10) {
                        return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        return vec4(0.84, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                }
            }
        }
        return vec4(0.88, BuiltinDielectricSelector(10.0), 0.0, 0.0);
    }

    if (material_id < MATERIAL_AMETHYST) {
        vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
        if (material_id < MATERIAL_GOLD_ORE) {
            if (material_id < MATERIAL_EMERALD_ORE) {
                if (material_id < MATERIAL_COPPER_ORE) {
                    if (material_id < MATERIAL_LAPIS_ORE) {
                        float emission = rgb.r - rgb.g <= -29.0 && rgb.g - rgb.b >= -6.5 ? 0.82 : 0.0;
                        return vec4(0.26, BuiltinDielectricSelector(10.0), emission, 0.0);
                    } else if (material_id < MATERIAL_COPPER_BULB_OFF) {
#ifdef ORE_SPECKLE_EMISSION
                        float emission = rgb.b - rgb.g >= 45.0 ? 0.35 : 0.0;
                        return vec4(0.68, BuiltinDielectricSelector(10.0), emission, 0.0);
#else
                        return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                    } else {
                        float luma = Rec709Luminance(albedo_srgb) * 255.0;
                        float roughness = mix(0.3, 0.12, LinearRemap(luma, 58.0, 149.0));
                        if (rgb.g >= 79.0) {
                            return vec4(0.14, 1.0, 0.0, 0.0);
                        }
                        return vec4(roughness, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                } else {
                    if (material_id < MATERIAL_CRYING_OBSIDIAN) {
                        if (rgb.r >= 177.5) {
#ifdef ORE_SPECKLE_EMISSION
                            return vec4(0.49, 1.0, 0.35, 0.0);
#else
                            return vec4(0.49, 1.0, 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                        }
                        return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (material_id < MATERIAL_DIAMOND_ORE) {
                            float emission = rgb.b >= 102.0 ? 0.24 : 0.0;
                            return vec4(0.26, BuiltinDielectricSelector(10.0), emission, 0.0);
                        } else {
                            if (rgb.r - rgb.g <= -40.0) {
#ifdef ORE_SPECKLE_EMISSION
                                return vec4(0.3, BuiltinDielectricSelector(44.0), 0.35, 0.0);
#else
                                return vec4(0.3, BuiltinDielectricSelector(44.0), 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                            }
                            return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            } else {
                if (material_id < MATERIAL_FILLED_CAULDRON) {
                    if (material_id < MATERIAL_END_ROD) {
                        if (rgb.r - rgb.g <= -37.0) {
#ifdef ORE_SPECKLE_EMISSION
                            return vec4(0.3, BuiltinDielectricSelector(44.0), 0.35, 0.0);
#else
                            return vec4(0.3, BuiltinDielectricSelector(44.0), 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                        }
                        return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (material_id < MATERIAL_EXPOSED_COPPER_BULB_OFF) {
                            float emission = rgb.r >= 212.0 ? 0.8 : 0.0;
                            if (rgb.r <= 212.0) {
                                return vec4(0.12, 1.0, emission, 0.0);
                            }
                            return vec4(0.98, BuiltinDielectricSelector(10.0), emission, 0.0);
                        } else {
                            if (rgb.g >= 107.0) {
                                return vec4(0.33, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.33, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                } else {
                    if (material_id < MATERIAL_FURNACE_LIT) {
                        if (rgb.r <= 134.0) {
                            return vec4(0.59, 1.0, 0.0, 0.0);
                        }
                        return vec4(0.58, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (material_id < MATERIAL_GILDED_BLACKSTONE) {
                            float warm = LinearRemap(rgb.r - rgb.b, 64.0, 96.0);
                            float hot = LinearRemap(Rec709Luminance(rgb), 220.0, 232.0);
                            return vec4(0.65, BuiltinDielectricSelector(10.0), 0.80 * max(warm, hot), 0.0);
                        } else {
                            if (rgb.r - rgb.g >= 13.5) {
                                return vec4(0.36, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.71, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            }
        } else {
            if (material_id < MATERIAL_POTTED_OPEN_EYEBLOSSOM) {
                if (material_id < MATERIAL_LAVA_CAULDRON) {
                    if (material_id < MATERIAL_IRON_ORE) {
                        if (rgb.r - rgb.b >= 37.0) {
#ifdef ORE_SPECKLE_EMISSION
                            return vec4(0.35, 1.0, 0.35, 0.0);
#else
                            return vec4(0.35, 1.0, 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                        }
                        return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (rgb.r - rgb.g >= 8.0) {
#ifdef ORE_SPECKLE_EMISSION
                            return vec4(0.52, 1.0, 0.35, 0.0);
#else
                            return vec4(0.52, 1.0, 0.0, 0.0);
#endif // ORE_SPECKLE_EMISSION
                        }
                        return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                } else {
                    if (material_id < MATERIAL_NETHER_GOLD_ORE) {
                        float emission = rgb.r >= 151.0 ? 0.85 : 0.0;
                        if (rgb.r <= 151.0) {
                            return vec4(0.59, 1.0, emission, 0.0);
                        }
                        return vec4(0.59, BuiltinDielectricSelector(10.0), emission, 0.0);
                    } else {
                        if (material_id < MATERIAL_NETHER_QUARTZ_ORE) {
                            if (rgb.r >= 156.0) {
                                return vec4(0.33, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.71, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        } else {
                            if (rgb.r >= 177.0) {
                                return vec4(0.34, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                            }
                            return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            } else {
                if (material_id < MATERIAL_RAIL_POWERED) {
                    if (material_id < MATERIAL_POWERED_RAIL_OFF) {
                        float emission = rgb.r - rgb.g >= 68.5 ? 0.4 : 0.0;
                        return vec4(0.82, BuiltinDielectricSelector(10.0), emission, 0.0);
                    } else {
                        if (material_id < MATERIAL_RAIL) {
                            if (rgb.g - rgb.b <= 19.0) {
                                return vec4(0.36, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.36, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        } else {
                            if (rgb.b >= 96.5) {
                                return vec4(0.36, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                } else {
                    if (material_id < MATERIAL_REDSTONE_ORE_LIT) {
                        float emission = rgb.g <= 35.0 ? 0.4 : 0.0;
                        if (rgb.r - rgb.g <= 5.5) {
                            return vec4(0.36, 1.0, emission, 0.0);
                        }
                        return vec4(0.5, BuiltinDielectricSelector(10.0), emission, 0.0);
                    } else {
                        if (material_id < MATERIAL_WEATHERED_COPPER_BULB_OFF) {
                            float emission = rgb.r - rgb.g >= 81.0 ? 0.4 : 0.0;
                            return vec4(0.67, BuiltinDielectricSelector(10.0), emission, 0.0);
                        } else {
                            if (rgb.g - rgb.b >= 18.0) {
                                return vec4(0.53, 1.0, 0.0, 0.0);
                            }
                            return vec4(0.53, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            }
        }
    }
    if (material_id < MATERIAL_CAMPFIRE_LIT) {
        if (material_id < MATERIAL_GLOWSTONE) {
            if (material_id < MATERIAL_CANDLE_CAKE) {
                if (material_id < MATERIAL_BLUE_ICE) {
                    if (material_id < MATERIAL_AMETHYST_BUD) {
                        return vec4(0.12, BuiltinDielectricSelector(44.0), 0.0, 95.0);
                    } else {
                        return vec4(0.12, BuiltinDielectricSelector(44.0), 0.0, 99.0);
                    }
                } else {
                    if (material_id < MATERIAL_CAMPFIRE_OFF) {
                        return vec4(0.12, BuiltinDielectricSelector(5.0), 0.0, 99.0);
                    } else {
                        return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                }
            } else {
                if (material_id < MATERIAL_DRY_MATTE44_F10) {
                    if (material_id < MATERIAL_DARK_ARCANE) {
                        return vec4(0.29, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        return vec4(0.62, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    }
                } else {
                    if (material_id < MATERIAL_FIRE) {
                        return vec4(0.44, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (material_id < MATERIAL_GLOW_BODY) {
                            float luma = Rec709Luminance(albedo_srgb) * 255.0;
                            return vec4(0.98, BuiltinDielectricSelector(10.0), mix(0.6, 0.95, LinearRemap(luma, 150.0, 240.0)), 0.0);
                        } else {
                            float luma = Rec709Luminance(albedo_srgb) * 255.0;
                            return vec4(0.12, BuiltinDielectricSelector(10.0), mix(0.7, 0.95, LinearRemap(luma, 180.0, 250.0)), 0.0);
                        }
                    }
                }
            }
        } else {
            if (material_id < MATERIAL_SCULK) {
                if (material_id < MATERIAL_LAVA) {
                    if (material_id < MATERIAL_HONEYCOMB) {
                        float luma = Rec709Luminance(albedo_srgb) * 255.0;
                        return vec4(0.5, BuiltinDielectricSelector(10.0), mix(0.6, 0.95, LinearRemap(luma, 150.0, 240.0)), 0.0);
                    } else {
                        return vec4(0.18, BuiltinDielectricSelector(8.0), 0.0, 0.0);
                    }
                } else {
                    if (material_id < MATERIAL_PACKED_ICE) {
                        float luma = Rec709Luminance(albedo_srgb) * 255.0;
                        return vec4(0.98, BuiltinDielectricSelector(10.0), mix(0.6, 0.95, LinearRemap(luma, 150.0, 240.0)), 0.0);
                    } else {
                        return vec4(0.12, BuiltinDielectricSelector(5.0), 0.0, 97.0);
                    }
                }
            } else {
                if (material_id < MATERIAL_SMOKER_OFF) {
                    if (material_id < MATERIAL_SEA_LANTERN) {
                        return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        float luma = Rec709Luminance(albedo_srgb) * 255.0;
                        return vec4(0.24, BuiltinDielectricSelector(10.0), mix(0.8, 0.95, LinearRemap(luma, 180.0, 234.0)), 0.0);
                    }
                } else {
                    if (material_id < MATERIAL_WAX) {
                        return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                    } else {
                        if (material_id < MATERIAL_CALIBRATED_SCULK) {
                            return vec4(0.29, BuiltinDielectricSelector(8.0), 0.0, 80.0);
                        } else {
                            return vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            }
        }
    }
    vec3 rgb = BuiltinAtlasRGB(atlas, atlas_uv);
    if (material_id < MATERIAL_MAGMA) {
        if (material_id < MATERIAL_ENCHANTING_TABLE) {
            if (material_id < MATERIAL_COPPER_LANTERN) {
                if (material_id < MATERIAL_COPPER_BULB_LIT) {
                    float emission = rgb.g - rgb.b >= 61.0 ? 0.9 : 0.0;
                    return vec4(0.8, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float luma = Rec709Luminance(albedo_srgb) * 255.0;
                    float emission = rgb.r >= 236.5 ? 0.9 : 0.0;
                    float roughness = mix(0.12, 0.3, LinearRemap(luma, 86.0, 246.0));
                    if (rgb.r <= 236.5 && rgb.g >= 76.5) {
                        return vec4(0.14, 1.0, emission, 0.0);
                    }
                    return vec4(roughness, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            } else {
                if (material_id < MATERIAL_COPPER_TORCH) {
                    float emission = rgb.r - rgb.b <= 8.0 && 2.0 * rgb.b - rgb.r - rgb.g <= -6.0 ? 0.86 : 0.0;
                    if (rgb.g <= 165.5 && 2.0 * rgb.g - rgb.r - rgb.b <= 107.5) {
                        return vec4(0.33, 1.0, emission, 0.0);
                    }
                    return vec4(0.43, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.g >= 128.5 ? 0.87 : 0.0;
                    return vec4(0.79, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            }
        } else {
            if (material_id < MATERIAL_JACK_O_LANTERN) {
                if (material_id < MATERIAL_EXPOSED_COPPER_BULB_LIT) {
                    float emission = rgb.g >= 123.0 ? 0.38 : 0.0;
                    return vec4(0.26, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.r - rgb.b >= 80.5 ? 0.85 : 0.0;
                    if (rgb.r >= 119.0 && 2.0 * rgb.b - rgb.r - rgb.g >= -81.5) {
                        return vec4(0.33, 1.0, emission, 0.0);
                    }
                    return vec4(0.33, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            } else {
                if (material_id < MATERIAL_LANTERN) {
                    float emission = rgb.g >= 168.0 && rgb.b >= 27.5 ? 0.92 : 0.0;
                    return vec4(0.72, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.g - rgb.b >= -10.5 ? 0.86 : 0.0;
                    if (rgb.g - rgb.b <= -10.5) {
                        return vec4(0.24, 1.0, emission, 0.0);
                    }
                    return vec4(0.24, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            }
        }
    } else {
        if (material_id < MATERIAL_SOUL_CAMPFIRE_LIT) {
            if (material_id < MATERIAL_REDSTONE_LAMP_LIT) {
                if (material_id < MATERIAL_OXIDIZED_COPPER_BULB_LIT) {
                    float emission = rgb.r >= 158.0 ? 0.7 : 0.0;
                    return vec4(0.58, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.r >= 124.0 ? 0.6 : 0.0;
                    return vec4(0.73, BuiltinDielectricSelector(17.0), emission, 0.0);
                }
            } else {
                if (material_id < MATERIAL_SMOKER_LIT) {
                    float emission = rgb.r >= 109.0 ? 0.85 : 0.0;
                    return vec4(0.44, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.r >= 200.5 && rgb.r - rgb.g <= 83.0 ? 0.8 : 0.0;
                    return vec4(0.68, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            }
        } else {
            if (material_id < MATERIAL_TORCH) {
                if (material_id < MATERIAL_STONECUTTER) {
                    float emission = rgb.g >= 162.0 ? 0.85 : 0.0;
                    return vec4(0.8, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    if (rgb.r >= 159.0) {
                        return vec4(0.18, 1.0, 0.0, 0.0);
                    }
                    return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            } else {
                if (material_id < MATERIAL_WEATHERED_COPPER_BULB_LIT) {
                    float emission = rgb.g >= 135.0 ? 0.9 : 0.0;
                    return vec4(0.79, BuiltinDielectricSelector(10.0), emission, 0.0);
                } else {
                    float emission = rgb.r >= 135.0 ? 0.75 : 0.0;
                    if (rgb.r <= 135.0 && rgb.g >= 114.0) {
                        return vec4(0.53, 1.0, emission, 0.0);
                    }
                    return vec4(0.53, BuiltinDielectricSelector(10.0), emission, 0.0);
                }
            }
        }
    }
}

#endif // defined(BUILTIN_PBR_ACTIVE)

#endif // LIB_MATERIAL_BUILTIN_PBR_GLSL
