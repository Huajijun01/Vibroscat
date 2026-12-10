#ifndef LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/material/builtin_pbr_common.glsl"

// Plant SSS prior for No PBR and oldPBR fallback.
float BuiltinPlantPriorByte(int material_id) {
    if (material_id < 257 || material_id > 367) return 0.0;
    if (material_id <= 310) {
        if (material_id <= 279) {
            if (material_id <= 268) {
                if (material_id <= 266) {
                    if (material_id <= 264) {
                        if (material_id <= 257) {
                            if (material_id == 257) return 122.0;
                        } else {
                            if (material_id == 264) return 122.0;
                        }
                    } else {
                        if (material_id == 266) return 122.0;
                    }
                } else {
                    if (material_id <= 267) {
                        if (material_id == 267) return 132.0;
                    } else {
                        if (material_id == 268) return 132.0;
                    }
                }
            } else {
                if (material_id <= 275) {
                    if (material_id <= 273) {
                        if (material_id <= 269) {
                            if (material_id == 269) return 132.0;
                        } else {
                            if (material_id == 273) return 71.0;
                        }
                    } else {
                        if (material_id == 275) return 132.0;
                    }
                } else {
                    if (material_id <= 278) {
                        if (material_id == 278) return 132.0;
                    } else {
                        if (material_id == 279) return 113.0;
                    }
                }
            }
        } else {
            if (material_id <= 296) {
                if (material_id <= 293) {
                    if (material_id <= 292) {
                        if (material_id <= 284) {
                            if (material_id == 284) return 113.0;
                        } else {
                            if (material_id == 292) return 113.0;
                        }
                    } else {
                        if (material_id == 293) return 113.0;
                    }
                } else {
                    if (material_id <= 295) {
                        if (material_id == 295) return 113.0;
                    } else {
                        if (material_id == 296) return 113.0;
                    }
                }
            } else {
                if (material_id <= 306) {
                    if (material_id <= 304) {
                        if (material_id <= 297) {
                            if (material_id == 297) return 113.0;
                        } else {
                            if (material_id == 304) return 113.0;
                        }
                    } else {
                        if (material_id == 306) return 103.0;
                    }
                } else {
                    if (material_id <= 309) {
                        if (material_id == 309) return 113.0;
                    } else {
                        if (material_id == 310) return 113.0;
                    }
                }
            }
        }
    } else {
        if (material_id <= 340) {
            if (material_id <= 320) {
                if (material_id <= 315) {
                    if (material_id <= 312) {
                        if (material_id <= 311) {
                            if (material_id == 311) return 122.0;
                        } else {
                            if (material_id == 312) return 122.0;
                        }
                    } else {
                        if (material_id == 315) return 122.0;
                    }
                } else {
                    if (material_id <= 317) {
                        if (material_id == 317) return 122.0;
                    } else {
                        if (material_id == 320) return 122.0;
                    }
                }
            } else {
                if (material_id <= 333) {
                    if (material_id <= 330) {
                        if (material_id <= 327) {
                            if (material_id == 327) return 103.0;
                        } else {
                            if (material_id == 330) return 103.0;
                        }
                    } else {
                        if (material_id == 333) return 103.0;
                    }
                } else {
                    if (material_id <= 338) {
                        if (material_id == 338) return 103.0;
                    } else {
                        if (material_id == 340) return 103.0;
                    }
                }
            }
        } else {
            if (material_id <= 354) {
                if (material_id <= 349) {
                    if (material_id <= 347) {
                        if (material_id <= 343) {
                            if (material_id == 343) return 122.0;
                        } else {
                            if (material_id == 347) return 122.0;
                        }
                    } else {
                        if (material_id == 349) return 122.0;
                    }
                } else {
                    if (material_id <= 350) {
                        if (material_id == 350) return 103.0;
                    } else {
                        if (material_id == 354) return 84.0;
                    }
                }
            } else {
                if (material_id <= 364) {
                    if (material_id <= 363) {
                        if (material_id <= 360) {
                            if (material_id == 360) return 76.0;
                        } else {
                            if (material_id == 363) return 76.0;
                        }
                    } else {
                        if (material_id == 364) return 76.0;
                    }
                } else {
                    if (material_id <= 365) {
                        if (material_id == 365) return 69.0;
                    } else {
                        if (material_id == 367) return 84.0;
                    }
                }
            }
        }
    }
    return 0.0;
}

#if defined(BUILTIN_PBR_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE)
// One compiled variant per terrain entry; the macro split precedes any ID comparison.
vec4 ResolveBuiltinTerrainMaterial(int material_id, sampler2D atlas, vec2 atlas_uv) {
#if defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    if (material_id <= 418) {
        if (material_id == 0) {
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 327) {
                if (material_id <= 293) {
                    if (material_id <= 273) {
                        if (material_id <= 267) {
                            if (material_id <= 264) {
                                if (material_id <= 257) {
                                    if (material_id == 257) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 230.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 264) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 220.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id <= 266) {
                                    if (material_id == 266) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 160.0);
                                    }
                                } else {
                                    if (material_id == 267) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 269) {
                                if (material_id <= 268) {
                                    if (material_id == 268) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                } else {
                                    if (material_id == 269) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            } else {
                                if (material_id == 273) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.88, 0.7, LinearRemap(builtin_value, 120.0, 210.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 279) {
                            if (material_id <= 278) {
                                if (material_id <= 275) {
                                    if (material_id == 275) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                    }
                                } else {
                                    if (material_id == 278) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 279) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 292) {
                                if (material_id <= 284) {
                                    if (material_id == 284) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.62, 0.45, LinearRemap(builtin_value, 100.0, 255.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 292) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                    }
                                }
                            } else {
                                if (material_id == 293) {
                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 310) {
                        if (material_id <= 304) {
                            if (material_id <= 296) {
                                if (material_id <= 295) {
                                    if (material_id == 295) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.95, 190.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 296) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                }
                            } else {
                                if (material_id <= 297) {
                                    if (material_id == 297) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 304) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 309) {
                                if (material_id <= 306) {
                                    if (material_id == 306) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            return vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.25, 130.0);
                                        }
                                        return vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.0, 130.0);
                                    }
                                } else {
                                    if (material_id == 309) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 310) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 315) {
                            if (material_id <= 312) {
                                if (material_id <= 311) {
                                    if (material_id == 311) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 80.0, 215.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 312) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.r - builtin_rgb.g >= 15.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 315) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 320) {
                                if (material_id <= 317) {
                                    if (material_id == 317) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 320) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 327) {
                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 365) {
                    if (material_id <= 349) {
                        if (material_id <= 340) {
                            if (material_id <= 333) {
                                if (material_id <= 330) {
                                    if (material_id == 330) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 110.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 333) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 338) {
                                    if (material_id == 338) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 340) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 347) {
                                if (material_id <= 343) {
                                    if (material_id == 343) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r - builtin_rgb.g >= 60.0 && builtin_rgb.g >= 80.0 && builtin_rgb.b >= 20.0)) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 120.0, 250.0)), BuiltinDielectricSelector(10.0), 0.6, 160.0);
                                        }
                                        return vec4(mix(0.82, 0.62, LinearRemap(builtin_value, 60.0, 150.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                } else {
                                    if (material_id == 347) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 349) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 360) {
                            if (material_id <= 354) {
                                if (material_id <= 350) {
                                    if (material_id == 350) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 354) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 40.0, 230.0)), BuiltinDielectricSelector(10.0), 0.0, 80.0);
                                    }
                                }
                            } else {
                                if (material_id == 360) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            }
                        } else {
                            if (material_id <= 364) {
                                if (material_id <= 363) {
                                    if (material_id == 363) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 75.0, 135.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                    }
                                } else {
                                    if (material_id == 364) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.55, 70.0);
                                        }
                                        return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                    }
                                }
                            } else {
                                if (material_id == 365) {
                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 396) {
                        if (material_id <= 378) {
                            if (material_id <= 377) {
                                if (material_id <= 367) {
                                    if (material_id == 367) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma <= 20.0) {
                                            return vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                                    }
                                } else {
                                    if (material_id == 377) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 378) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                    return vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 395) {
                                if (material_id <= 383) {
                                    if (material_id == 383) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 395) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.62, 0.45, LinearRemap(builtin_value, 100.0, 255.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 396) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 407) {
                            if (material_id <= 400) {
                                if (material_id <= 398) {
                                    if (material_id == 398) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.95, 190.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 400) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 407) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 416) {
                                if (material_id <= 410) {
                                    if (material_id == 410) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 416) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 40.0, 230.0)), BuiltinDielectricSelector(10.0), 0.0, 80.0);
                                    }
                                }
                            } else {
                                if (material_id == 418) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                }
                            }
                        }
                    }
                }
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        }
    } else {
        if (material_id <= 512) {
            if (material_id == 512) {
                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                float builtin_luma = Rec709Luminance(builtin_rgb);
                if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 1086) {
                if (material_id <= 1068) {
                    if (material_id <= 1046) {
                        if (material_id <= 587) {
                            if (material_id <= 577) {
                                if (material_id == 577) {
                                    return vec4(0.64, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 587) {
                                    return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                }
                            }
                        } else {
                            if (material_id <= 613) {
                                if (material_id == 613) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 180.0) {
                                        return vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                    }
                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1046) {
                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1065) {
                            if (material_id <= 1057) {
                                if (material_id == 1057) {
                                    return vec4(0.05, BuiltinDielectricSelector(12.0), 0.1, 0.0);
                                }
                            } else {
                                if (material_id == 1065) {
                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 1068) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                }
                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 1076) {
                        if (material_id <= 1073) {
                            if (material_id <= 1069) {
                                if (material_id == 1069) {
                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1073) {
                                    return vec4(0.2, 1.0, 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1075) {
                                if (material_id == 1075) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                        return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1076) {
                                    return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1085) {
                            if (material_id <= 1077) {
                                if (material_id == 1077) {
                                    return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1085) {
                                    return vec4(0.05, BuiltinDielectricSelector(12.0), 0.27, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 1086) {
                                return vec4(0.05, BuiltinDielectricSelector(12.0), 0.33, 0.0);
                            }
                        }
                    }
                }
                return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
            } else {
                if (material_id <= 1387) {
                    if (material_id <= 1331) {
                        if (material_id <= 1327) {
                            if (material_id <= 1324) {
                                if (material_id == 1324) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1327) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1328) {
                                if (material_id == 1328) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1331) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1333) {
                            if (material_id <= 1332) {
                                if (material_id == 1332) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1333) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1334) {
                                if (material_id == 1334) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1359) {
                                    return vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id <= 1877) {
                        if (material_id <= 1845) {
                            if (material_id <= 1839) {
                                if (material_id == 1839) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 120.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                    return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1845) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 150.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                    return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1856) {
                                if (material_id == 1856) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                        return vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                    if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                        return vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1877) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 180.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                    return vec4(0.45, 1.0, 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1879) {
                            if (material_id <= 1878) {
                                if (material_id == 1878) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 110.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                    }
                                    return vec4(0.45, 1.0, 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1879) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if (builtin_rgb.g >= 170.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                    if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                        return vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                    return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1904) {
                                if (material_id == 1904) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                    }
                                    if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                    }
                                    return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 1933) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                    }
                                    if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                    }
                                    return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            }
        }
    }
#elif defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
    if (material_id <= 418) {
        if (material_id == 0) {
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 367) {
                if (material_id <= 327) {
                    if (material_id <= 310) {
                        if (material_id <= 309) {
                            if (material_id <= 304) {
                                if (material_id == 304) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                }
                            } else {
                                if (material_id == 309) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                }
                            }
                        } else {
                            if (material_id == 310) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                            }
                        }
                    } else {
                        if (material_id <= 320) {
                            if (material_id <= 317) {
                                if (material_id == 317) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                }
                            } else {
                                if (material_id == 320) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                }
                            }
                        } else {
                            if (material_id == 327) {
                                return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 350) {
                        if (material_id <= 338) {
                            if (material_id <= 333) {
                                if (material_id == 333) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                    return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 338) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id == 350) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                            }
                        }
                    } else {
                        if (material_id <= 360) {
                            if (material_id == 360) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                            }
                        } else {
                            if (material_id == 367) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if (builtin_chroma <= 20.0) {
                                    return vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 398) {
                    if (material_id <= 383) {
                        if (material_id <= 378) {
                            if (material_id <= 377) {
                                if (material_id == 377) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 378) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                    return vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 383) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                            }
                        }
                    } else {
                        if (material_id <= 396) {
                            if (material_id <= 395) {
                                if (material_id == 395) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.62, 0.45, LinearRemap(builtin_value, 100.0, 255.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 396) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id == 398) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.95, 190.0);
                                }
                                return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 410) {
                        if (material_id <= 407) {
                            if (material_id <= 400) {
                                if (material_id == 400) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            } else {
                                if (material_id == 407) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id == 410) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                                return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id <= 416) {
                            if (material_id == 416) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 40.0, 230.0)), BuiltinDielectricSelector(10.0), 0.0, 80.0);
                            }
                        } else {
                            if (material_id == 418) {
                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                                return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                            }
                        }
                    }
                }
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        }
    } else {
        if (material_id <= 512) {
            if (material_id == 512) {
                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                float builtin_luma = Rec709Luminance(builtin_rgb);
                if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 1086) {
                if (material_id <= 576) {
                    if (material_id <= 575) {
                        if (material_id == 575) {
                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    } else {
                        if (material_id == 576) {
                            return vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id <= 634) {
                        if (material_id <= 610) {
                            if (material_id <= 592) {
                                if (material_id <= 583) {
                                    if (material_id <= 580) {
                                        if (material_id <= 578) {
                                            if (material_id <= 577) {
                                                if (material_id == 577) {
                                                    return vec4(0.64, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 578) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id <= 579) {
                                                if (material_id == 579) {
                                                    return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 580) {
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        }
                                    } else {
                                        if (material_id <= 582) {
                                            if (material_id <= 581) {
                                                if (material_id == 581) {
                                                    return vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 582) {
                                                    return vec4(0.38, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 583) {
                                                return vec4(0.16, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 587) {
                                        if (material_id <= 585) {
                                            if (material_id <= 584) {
                                                if (material_id == 584) {
                                                    return vec4(0.31, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 585) {
                                                    return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 587) {
                                                return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 589) {
                                            if (material_id <= 588) {
                                                if (material_id == 588) {
                                                    return vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                                }
                                            } else {
                                                if (material_id == 589) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 592) {
                                                return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 602) {
                                    if (material_id <= 596) {
                                        if (material_id <= 594) {
                                            if (material_id <= 593) {
                                                if (material_id == 593) {
                                                    return vec4(0.3, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 594) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 596) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 598) {
                                            if (material_id <= 597) {
                                                if (material_id == 597) {
                                                    return vec4(0.74, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 598) {
                                                    return vec4(0.79, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 602) {
                                                return vec4(0.22, BuiltinDielectricSelector(12.0), 0.0, 92.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 607) {
                                        if (material_id <= 606) {
                                            if (material_id <= 604) {
                                                if (material_id == 604) {
                                                    return vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                                }
                                            } else {
                                                if (material_id == 606) {
                                                    return vec4(0.1, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 607) {
                                                return vec4(0.09, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 609) {
                                            if (material_id <= 608) {
                                                if (material_id == 608) {
                                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 609) {
                                                    return vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 610) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.r - builtin_rgb.b <= 40.0) {
                                                    return vec4(0.66, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 622) {
                                if (material_id <= 616) {
                                    if (material_id <= 613) {
                                        if (material_id <= 612) {
                                            if (material_id <= 611) {
                                                if (material_id == 611) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r <= -55.0) {
                                                        return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 612) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 5.0) {
                                                        return vec4(0.58, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 613) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                if (builtin_luma >= 180.0) {
                                                    return vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                                }
                                                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 615) {
                                            if (material_id <= 614) {
                                                if (material_id == 614) {
                                                    return vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 615) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma <= 80.0) {
                                                        return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 616) {
                                                return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 619) {
                                        if (material_id <= 618) {
                                            if (material_id <= 617) {
                                                if (material_id == 617) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 618) {
                                                    return vec4(0.84, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 619) {
                                                return vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 621) {
                                            if (material_id <= 620) {
                                                if (material_id == 620) {
                                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 621) {
                                                    return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 622) {
                                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 628) {
                                    if (material_id <= 625) {
                                        if (material_id <= 624) {
                                            if (material_id <= 623) {
                                                if (material_id == 623) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 624) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 625) {
                                                return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 627) {
                                            if (material_id <= 626) {
                                                if (material_id == 626) {
                                                    return vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 627) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 628) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                    return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                                return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 631) {
                                        if (material_id <= 630) {
                                            if (material_id <= 629) {
                                                if (material_id == 629) {
                                                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 630) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                        return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 631) {
                                                return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 633) {
                                            if (material_id <= 632) {
                                                if (material_id == 632) {
                                                    return vec4(0.69, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 633) {
                                                    return vec4(0.81, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 634) {
                                                return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1043) {
                            if (material_id <= 646) {
                                if (material_id <= 640) {
                                    if (material_id <= 637) {
                                        if (material_id <= 636) {
                                            if (material_id <= 635) {
                                                if (material_id == 635) {
                                                    return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 636) {
                                                    return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 637) {
                                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 639) {
                                            if (material_id <= 638) {
                                                if (material_id == 638) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 639) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 640) {
                                                return vec4(0.4, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 643) {
                                        if (material_id <= 642) {
                                            if (material_id <= 641) {
                                                if (material_id == 641) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 642) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 643) {
                                                return vec4(0.32, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 645) {
                                            if (material_id <= 644) {
                                                if (material_id == 644) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 645) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 646) {
                                                return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1030) {
                                    if (material_id <= 1025) {
                                        if (material_id <= 1024) {
                                            if (material_id <= 647) {
                                                if (material_id == 647) {
                                                    return vec4(0.59, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1024) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma <= 65.0) {
                                                        return vec4(0.8, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1025) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                if (builtin_luma <= 45.0) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1028) {
                                            if (material_id <= 1026) {
                                                if (material_id == 1026) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 40.0) {
                                                        return vec4(0.6, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1028) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_rgb.r - builtin_rgb.g >= 40.0) {
                                                        return vec4(0.5, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    if (builtin_chroma >= 35.0) {
                                                        return vec4(0.45, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1030) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                if (builtin_chroma >= 74.0) {
                                                    return vec4(0.35, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1038) {
                                        if (material_id <= 1036) {
                                            if (material_id <= 1032) {
                                                if (material_id == 1032) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 90.0) {
                                                        return vec4(0.85, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.4), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1036) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.b - builtin_rgb.r >= 60.0) {
                                                        return vec4(0.45, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1038) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                if (builtin_chroma >= 60.0) {
                                                    return vec4(0.05, BuiltinDielectricSelector(44.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1042) {
                                            if (material_id <= 1040) {
                                                if (material_id == 1040) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 50.0) {
                                                        return vec4(0.05, BuiltinDielectricSelector(13.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1042) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma >= 150.0) {
                                                        return vec4(0.3, BuiltinDielectricSelector(12.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(mix(0.849, 0.544, LinearRemap(builtin_luma, 31.0, 80.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1043) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                if (builtin_rgb.g - builtin_rgb.b >= 30.0) {
                                                    return vec4(0.35, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(mix(0.849, 0.544, LinearRemap(builtin_luma, 31.0, 80.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1055) {
                                if (material_id <= 1049) {
                                    if (material_id <= 1046) {
                                        if (material_id <= 1045) {
                                            if (material_id <= 1044) {
                                                if (material_id == 1044) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_rgb.g - builtin_rgb.b >= 40.0) {
                                                        return vec4(0.4, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(mix(0.84, 0.711, LinearRemap(builtin_luma, 17.0, 59.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1045) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1046) {
                                                return vec4(0.35, 1.0, 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1048) {
                                            if (material_id <= 1047) {
                                                if (material_id == 1047) {
                                                    return vec4(0.25, 1.0, 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1048) {
                                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1049) {
                                                return vec4(0.65, 1.0, 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1052) {
                                        if (material_id <= 1051) {
                                            if (material_id <= 1050) {
                                                if (material_id == 1050) {
                                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1051) {
                                                    return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1052) {
                                                return vec4(0.05, BuiltinDielectricSelector(44.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1054) {
                                            if (material_id <= 1053) {
                                                if (material_id == 1053) {
                                                    return vec4(0.05, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1054) {
                                                    return vec4(0.25, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1055) {
                                                return vec4(0.05, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1068) {
                                    if (material_id <= 1064) {
                                        if (material_id <= 1063) {
                                            if (material_id <= 1058) {
                                                if (material_id == 1058) {
                                                    return vec4(0.08, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1063) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    return vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1064) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                if (builtin_chroma >= 60.0) {
                                                    return vec4(0.25, BuiltinDielectricSelector(10.0), 0.67, 0.0);
                                                }
                                                return vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1066) {
                                            if (material_id <= 1065) {
                                                if (material_id == 1065) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1066) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.r - builtin_rgb.g <= -65.0) {
                                                        return vec4(0.7, BuiltinDielectricSelector(10.0), 0.4, 0.0);
                                                    }
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1068) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                                }
                                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1075) {
                                        if (material_id <= 1073) {
                                            if (material_id <= 1069) {
                                                if (material_id == 1069) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1073) {
                                                    return vec4(0.2, 1.0, 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1075) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                                    return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                                return vec4(0.35, 1.0, 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1077) {
                                            if (material_id <= 1076) {
                                                if (material_id == 1076) {
                                                    return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1077) {
                                                    return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1082) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.6, 0.48, LinearRemap(builtin_luma, 56.0, 90.0)), 1.0, 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            } else {
                if (material_id <= 1387) {
                    if (material_id <= 1310) {
                        if (material_id <= 1295) {
                            if (material_id <= 1287) {
                                if (material_id <= 1283) {
                                    if (material_id <= 1281) {
                                        if (material_id <= 1280) {
                                            if (material_id == 1280) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 44.4, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1281) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 44.4, 123.4)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1282) {
                                            if (material_id == 1282) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.62, LinearRemap(builtin_luma, 26.1, 101.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1283) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.9, 0.82, LinearRemap(builtin_luma, 26.1, 61.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1285) {
                                        if (material_id <= 1284) {
                                            if (material_id == 1284) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.74, 0.58, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1285) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.76, 0.64, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1286) {
                                            if (material_id == 1286) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.62, LinearRemap(builtin_luma, 48.9, 142.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1287) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 100.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1291) {
                                    if (material_id <= 1289) {
                                        if (material_id <= 1288) {
                                            if (material_id == 1288) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 71.2, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1289) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 75.3, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1290) {
                                            if (material_id == 1290) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1291) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1293) {
                                        if (material_id <= 1292) {
                                            if (material_id == 1292) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 52.3, 241.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1293) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 52.3, 116.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1294) {
                                            if (material_id == 1294) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.78, 0.62, LinearRemap(builtin_luma, 26.3, 204.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1295) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.74, LinearRemap(builtin_luma, 26.3, 60.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1303) {
                                if (material_id <= 1299) {
                                    if (material_id <= 1297) {
                                        if (material_id <= 1296) {
                                            if (material_id == 1296) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 42.0, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1297) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1298) {
                                            if (material_id == 1298) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 26.1, 84.5)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1299) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 26.1, 68.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1301) {
                                        if (material_id <= 1300) {
                                            if (material_id == 1300) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 41.6, 134.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1301) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 41.6, 118.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1302) {
                                            if (material_id == 1302) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 104.4, 163.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1303) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 77.6, 102.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1307) {
                                    if (material_id <= 1305) {
                                        if (material_id <= 1304) {
                                            if (material_id == 1304) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 143.3, 194.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1305) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 112.8, 151.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1306) {
                                            if (material_id == 1306) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 92.8, 117.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1307) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 39.3, 65.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1309) {
                                        if (material_id <= 1308) {
                                            if (material_id == 1308) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 200.6, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1309) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 140.9, 198.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1310) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 42.0, 76.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1325) {
                            if (material_id <= 1318) {
                                if (material_id <= 1314) {
                                    if (material_id <= 1312) {
                                        if (material_id <= 1311) {
                                            if (material_id == 1311) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 58.7, 90.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1312) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 83.6, 145.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1313) {
                                            if (material_id == 1313) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.3, 160.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1314) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 61.8, 105.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1316) {
                                        if (material_id <= 1315) {
                                            if (material_id == 1315) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 140.0, 201.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1316) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 75.6, 149.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1317) {
                                            if (material_id == 1317) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.6, 123.7)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1318) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 28.2, 59.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1322) {
                                    if (material_id <= 1320) {
                                        if (material_id <= 1319) {
                                            if (material_id == 1319) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 181.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1320) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 147.9, 207.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1321) {
                                            if (material_id == 1321) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 42.0, 88.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1322) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 38.1, 79.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1324) {
                                        if (material_id <= 1323) {
                                            if (material_id == 1323) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 47.5, 124.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1324) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1325) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 54.5, 118.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1333) {
                                if (material_id <= 1329) {
                                    if (material_id <= 1327) {
                                        if (material_id <= 1326) {
                                            if (material_id == 1326) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 140.0, 246.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1327) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1328) {
                                            if (material_id == 1328) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1329) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 28.2, 79.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1331) {
                                        if (material_id <= 1330) {
                                            if (material_id == 1330) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1331) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1332) {
                                            if (material_id == 1332) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1333) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1383) {
                                    if (material_id <= 1358) {
                                        if (material_id <= 1334) {
                                            if (material_id == 1334) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1358) {
                                                return vec4(0.45, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1359) {
                                            if (material_id == 1359) {
                                                return vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1383) {
                                                return vec4(0.97, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1386) {
                                        if (material_id <= 1384) {
                                            if (material_id == 1384) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1386) {
                                                return vec4(0.6, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1387) {
                                            return vec4(0.3, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id <= 1871) {
                        if (material_id <= 1858) {
                            if (material_id <= 1839) {
                                if (material_id <= 1811) {
                                    if (material_id <= 1801) {
                                        if (material_id == 1801) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.r - builtin_rgb.g >= 120.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                            }
                                            if (builtin_rgb.b - builtin_rgb.r >= 80.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                            }
                                            if (builtin_luma >= 140.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1811) {
                                            return vec4(0.3, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1839) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma >= 120.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1856) {
                                    if (material_id <= 1845) {
                                        if (material_id == 1845) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if (builtin_chroma >= 150.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1856) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                                return vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                                return vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                            return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1858) {
                                        return vec4(0.35, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1869) {
                                if (material_id <= 1865) {
                                    if (material_id <= 1861) {
                                        if (material_id == 1861) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            if (builtin_rgb.r - builtin_rgb.g >= 50.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1865) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 150.0) {
                                                return vec4(0.2, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1869) {
                                        return vec4(0.6, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1870) {
                                    if (material_id == 1870) {
                                        return vec4(0.4, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                } else {
                                    if (material_id == 1871) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma >= 120.0) {
                                            return vec4(0.55, BuiltinDielectricSelector(10.0), 0.75, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1879) {
                            if (material_id <= 1876) {
                                if (material_id <= 1875) {
                                    if (material_id <= 1872) {
                                        if (material_id == 1872) {
                                            return vec4(0.55, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1875) {
                                            return vec4(0.85, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1876) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1878) {
                                    if (material_id <= 1877) {
                                        if (material_id == 1877) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.45, 1.0, 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1878) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 110.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                            }
                                            return vec4(0.45, 1.0, 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1879) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        if (builtin_rgb.g >= 170.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                            return vec4(0.35, 1.0, 0.0, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1887) {
                                if (material_id <= 1884) {
                                    if (material_id <= 1881) {
                                        if (material_id == 1881) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1884) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.72, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1887) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.48, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1890) {
                                    if (material_id == 1890) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.24, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 1904) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                        }
                                        if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            }
        }
    }
#else
    if (material_id <= 418) {
        if (material_id == 0) {
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 327) {
                if (material_id <= 293) {
                    if (material_id <= 273) {
                        if (material_id <= 267) {
                            if (material_id <= 264) {
                                if (material_id <= 257) {
                                    if (material_id == 257) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 230.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 264) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 220.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id <= 266) {
                                    if (material_id == 266) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 160.0);
                                    }
                                } else {
                                    if (material_id == 267) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 269) {
                                if (material_id <= 268) {
                                    if (material_id == 268) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                } else {
                                    if (material_id == 269) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            } else {
                                if (material_id == 273) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.88, 0.7, LinearRemap(builtin_value, 120.0, 210.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 279) {
                            if (material_id <= 278) {
                                if (material_id <= 275) {
                                    if (material_id == 275) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                    }
                                } else {
                                    if (material_id == 278) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 279) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 292) {
                                if (material_id <= 284) {
                                    if (material_id == 284) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.62, 0.45, LinearRemap(builtin_value, 100.0, 255.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 292) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                    }
                                }
                            } else {
                                if (material_id == 293) {
                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 310) {
                        if (material_id <= 304) {
                            if (material_id <= 296) {
                                if (material_id <= 295) {
                                    if (material_id == 295) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.95, 190.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 296) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                }
                            } else {
                                if (material_id <= 297) {
                                    if (material_id == 297) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 304) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 309) {
                                if (material_id <= 306) {
                                    if (material_id == 306) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            return vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.25, 130.0);
                                        }
                                        return vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.0, 130.0);
                                    }
                                } else {
                                    if (material_id == 309) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 310) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 315) {
                            if (material_id <= 312) {
                                if (material_id <= 311) {
                                    if (material_id == 311) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 80.0, 215.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 312) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.r - builtin_rgb.g >= 15.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 315) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 320) {
                                if (material_id <= 317) {
                                    if (material_id == 317) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 320) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 327) {
                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 365) {
                    if (material_id <= 349) {
                        if (material_id <= 340) {
                            if (material_id <= 333) {
                                if (material_id <= 330) {
                                    if (material_id == 330) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 110.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 333) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 338) {
                                    if (material_id == 338) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 340) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 347) {
                                if (material_id <= 343) {
                                    if (material_id == 343) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r - builtin_rgb.g >= 60.0 && builtin_rgb.g >= 80.0 && builtin_rgb.b >= 20.0)) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 120.0, 250.0)), BuiltinDielectricSelector(10.0), 0.6, 160.0);
                                        }
                                        return vec4(mix(0.82, 0.62, LinearRemap(builtin_value, 60.0, 150.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                } else {
                                    if (material_id == 347) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 349) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 360) {
                            if (material_id <= 354) {
                                if (material_id <= 350) {
                                    if (material_id == 350) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 354) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 40.0, 230.0)), BuiltinDielectricSelector(10.0), 0.0, 80.0);
                                    }
                                }
                            } else {
                                if (material_id == 360) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            }
                        } else {
                            if (material_id <= 364) {
                                if (material_id <= 363) {
                                    if (material_id == 363) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 75.0, 135.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                    }
                                } else {
                                    if (material_id == 364) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.55, 70.0);
                                        }
                                        return vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                    }
                                }
                            } else {
                                if (material_id == 365) {
                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 396) {
                        if (material_id <= 378) {
                            if (material_id <= 377) {
                                if (material_id <= 367) {
                                    if (material_id == 367) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma <= 20.0) {
                                            return vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                                    }
                                } else {
                                    if (material_id == 377) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 378) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                    return vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 395) {
                                if (material_id <= 383) {
                                    if (material_id == 383) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 395) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.62, 0.45, LinearRemap(builtin_value, 100.0, 255.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 396) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 407) {
                            if (material_id <= 400) {
                                if (material_id <= 398) {
                                    if (material_id == 398) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.95, 190.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                    }
                                } else {
                                    if (material_id == 400) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 407) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 416) {
                                if (material_id <= 410) {
                                    if (material_id == 410) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                            return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                        }
                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 416) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                            return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                        return vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 40.0, 230.0)), BuiltinDielectricSelector(10.0), 0.0, 80.0);
                                    }
                                }
                            } else {
                                if (material_id == 418) {
                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        return vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                }
                            }
                        }
                    }
                }
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        }
    } else {
        if (material_id <= 512) {
            if (material_id == 512) {
                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                float builtin_luma = Rec709Luminance(builtin_rgb);
                if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                    return vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
            }
            return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
        } else {
            if (material_id <= 1086) {
                if (material_id <= 576) {
                    if (material_id <= 575) {
                        if (material_id == 575) {
                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    } else {
                        if (material_id == 576) {
                            return vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id <= 635) {
                        if (material_id <= 610) {
                            if (material_id <= 592) {
                                if (material_id <= 583) {
                                    if (material_id <= 580) {
                                        if (material_id <= 578) {
                                            if (material_id <= 577) {
                                                if (material_id == 577) {
                                                    return vec4(0.64, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 578) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id <= 579) {
                                                if (material_id == 579) {
                                                    return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 580) {
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        }
                                    } else {
                                        if (material_id <= 582) {
                                            if (material_id <= 581) {
                                                if (material_id == 581) {
                                                    return vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 582) {
                                                    return vec4(0.38, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 583) {
                                                return vec4(0.16, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 587) {
                                        if (material_id <= 585) {
                                            if (material_id <= 584) {
                                                if (material_id == 584) {
                                                    return vec4(0.31, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 585) {
                                                    return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 587) {
                                                return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 589) {
                                            if (material_id <= 588) {
                                                if (material_id == 588) {
                                                    return vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                                }
                                            } else {
                                                if (material_id == 589) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 592) {
                                                return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 602) {
                                    if (material_id <= 596) {
                                        if (material_id <= 594) {
                                            if (material_id <= 593) {
                                                if (material_id == 593) {
                                                    return vec4(0.3, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 594) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 596) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 598) {
                                            if (material_id <= 597) {
                                                if (material_id == 597) {
                                                    return vec4(0.74, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 598) {
                                                    return vec4(0.79, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 602) {
                                                return vec4(0.22, BuiltinDielectricSelector(12.0), 0.0, 92.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 607) {
                                        if (material_id <= 606) {
                                            if (material_id <= 604) {
                                                if (material_id == 604) {
                                                    return vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                                }
                                            } else {
                                                if (material_id == 606) {
                                                    return vec4(0.1, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 607) {
                                                return vec4(0.09, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 609) {
                                            if (material_id <= 608) {
                                                if (material_id == 608) {
                                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 609) {
                                                    return vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 610) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.r - builtin_rgb.b <= 40.0) {
                                                    return vec4(0.66, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                                return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 623) {
                                if (material_id <= 617) {
                                    if (material_id <= 614) {
                                        if (material_id <= 612) {
                                            if (material_id <= 611) {
                                                if (material_id == 611) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r <= -55.0) {
                                                        return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 612) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 5.0) {
                                                        return vec4(0.58, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id <= 613) {
                                                if (material_id == 613) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma >= 180.0) {
                                                        return vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                                    }
                                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 614) {
                                                    return vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        }
                                    } else {
                                        if (material_id <= 616) {
                                            if (material_id <= 615) {
                                                if (material_id == 615) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma <= 80.0) {
                                                        return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 616) {
                                                    return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 617) {
                                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 620) {
                                        if (material_id <= 619) {
                                            if (material_id <= 618) {
                                                if (material_id == 618) {
                                                    return vec4(0.84, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 619) {
                                                    return vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 620) {
                                                return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 622) {
                                            if (material_id <= 621) {
                                                if (material_id == 621) {
                                                    return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 622) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 623) {
                                                return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 629) {
                                    if (material_id <= 626) {
                                        if (material_id <= 625) {
                                            if (material_id <= 624) {
                                                if (material_id == 624) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 625) {
                                                    return vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 626) {
                                                return vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 628) {
                                            if (material_id <= 627) {
                                                if (material_id == 627) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 628) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                        return vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 629) {
                                                return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 632) {
                                        if (material_id <= 631) {
                                            if (material_id <= 630) {
                                                if (material_id == 630) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                        return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 631) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 632) {
                                                return vec4(0.69, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 634) {
                                            if (material_id <= 633) {
                                                if (material_id == 633) {
                                                    return vec4(0.81, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 634) {
                                                    return vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 635) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1045) {
                            if (material_id <= 1024) {
                                if (material_id <= 642) {
                                    if (material_id <= 639) {
                                        if (material_id <= 637) {
                                            if (material_id <= 636) {
                                                if (material_id == 636) {
                                                    return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 637) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id <= 638) {
                                                if (material_id == 638) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 639) {
                                                    return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        }
                                    } else {
                                        if (material_id <= 641) {
                                            if (material_id <= 640) {
                                                if (material_id == 640) {
                                                    return vec4(0.4, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 641) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 642) {
                                                return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 645) {
                                        if (material_id <= 644) {
                                            if (material_id <= 643) {
                                                if (material_id == 643) {
                                                    return vec4(0.32, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 644) {
                                                    return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 645) {
                                                return vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 647) {
                                            if (material_id <= 646) {
                                                if (material_id == 646) {
                                                    return vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 647) {
                                                    return vec4(0.59, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1024) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                if (builtin_luma <= 65.0) {
                                                    return vec4(0.8, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1036) {
                                    if (material_id <= 1028) {
                                        if (material_id <= 1026) {
                                            if (material_id <= 1025) {
                                                if (material_id == 1025) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_luma <= 45.0) {
                                                        return vec4(0.8, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1026) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 40.0) {
                                                        return vec4(0.6, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1028) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                if (builtin_rgb.r - builtin_rgb.g >= 40.0) {
                                                    return vec4(0.5, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                }
                                                if (builtin_chroma >= 35.0) {
                                                    return vec4(0.45, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1032) {
                                            if (material_id <= 1030) {
                                                if (material_id == 1030) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 74.0) {
                                                        return vec4(0.35, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1032) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 90.0) {
                                                        return vec4(0.85, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.4), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1036) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.b - builtin_rgb.r >= 60.0) {
                                                    return vec4(0.45, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1042) {
                                        if (material_id <= 1040) {
                                            if (material_id <= 1038) {
                                                if (material_id == 1038) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 60.0) {
                                                        return vec4(0.05, BuiltinDielectricSelector(44.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1040) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 50.0) {
                                                        return vec4(0.05, BuiltinDielectricSelector(13.0), BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1042) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                if (builtin_luma >= 150.0) {
                                                    return vec4(0.3, BuiltinDielectricSelector(12.0), BuiltinOreGlow(0.35), 0.0);
                                                }
                                                return vec4(mix(0.849, 0.544, LinearRemap(builtin_luma, 31.0, 80.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1044) {
                                            if (material_id <= 1043) {
                                                if (material_id == 1043) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_rgb.g - builtin_rgb.b >= 30.0) {
                                                        return vec4(0.35, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(mix(0.849, 0.544, LinearRemap(builtin_luma, 31.0, 80.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1044) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    if (builtin_rgb.g - builtin_rgb.b >= 40.0) {
                                                        return vec4(0.4, 1.0, BuiltinOreGlow(0.35), 0.0);
                                                    }
                                                    return vec4(mix(0.84, 0.711, LinearRemap(builtin_luma, 17.0, 59.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1045) {
                                                return vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1063) {
                                if (material_id <= 1052) {
                                    if (material_id <= 1049) {
                                        if (material_id <= 1047) {
                                            if (material_id <= 1046) {
                                                if (material_id == 1046) {
                                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1047) {
                                                    return vec4(0.25, 1.0, 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id <= 1048) {
                                                if (material_id == 1048) {
                                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1049) {
                                                    return vec4(0.65, 1.0, 0.0, 0.0);
                                                }
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1051) {
                                            if (material_id <= 1050) {
                                                if (material_id == 1050) {
                                                    return vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1051) {
                                                    return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1052) {
                                                return vec4(0.05, BuiltinDielectricSelector(44.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1055) {
                                        if (material_id <= 1054) {
                                            if (material_id <= 1053) {
                                                if (material_id == 1053) {
                                                    return vec4(0.05, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1054) {
                                                    return vec4(0.25, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1055) {
                                                return vec4(0.05, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1058) {
                                            if (material_id <= 1057) {
                                                if (material_id == 1057) {
                                                    return vec4(0.05, BuiltinDielectricSelector(12.0), 0.1, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1058) {
                                                    return vec4(0.08, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1063) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1073) {
                                    if (material_id <= 1066) {
                                        if (material_id <= 1065) {
                                            if (material_id <= 1064) {
                                                if (material_id == 1064) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                                    if (builtin_chroma >= 60.0) {
                                                        return vec4(0.25, BuiltinDielectricSelector(10.0), 0.67, 0.0);
                                                    }
                                                    return vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1065) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1066) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                if (builtin_rgb.r - builtin_rgb.g <= -65.0) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.4, 0.0);
                                                }
                                                return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1069) {
                                            if (material_id <= 1068) {
                                                if (material_id == 1068) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                                        return vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                                    }
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1069) {
                                                    return vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1073) {
                                                return vec4(0.2, 1.0, 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1077) {
                                        if (material_id <= 1076) {
                                            if (material_id <= 1075) {
                                                if (material_id == 1075) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                                        return vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                    }
                                                    return vec4(0.35, 1.0, 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1076) {
                                                    return vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1077) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1085) {
                                            if (material_id <= 1082) {
                                                if (material_id == 1082) {
                                                    vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                                    return vec4(mix(0.6, 0.48, LinearRemap(builtin_luma, 56.0, 90.0)), 1.0, 0.0, 0.0);
                                                }
                                            } else {
                                                if (material_id == 1085) {
                                                    return vec4(0.05, BuiltinDielectricSelector(12.0), 0.27, 0.0);
                                                }
                                            }
                                        } else {
                                            if (material_id == 1086) {
                                                return vec4(0.05, BuiltinDielectricSelector(12.0), 0.33, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            } else {
                if (material_id <= 1387) {
                    if (material_id <= 1310) {
                        if (material_id <= 1295) {
                            if (material_id <= 1287) {
                                if (material_id <= 1283) {
                                    if (material_id <= 1281) {
                                        if (material_id <= 1280) {
                                            if (material_id == 1280) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 44.4, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1281) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 44.4, 123.4)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1282) {
                                            if (material_id == 1282) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.62, LinearRemap(builtin_luma, 26.1, 101.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1283) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.9, 0.82, LinearRemap(builtin_luma, 26.1, 61.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1285) {
                                        if (material_id <= 1284) {
                                            if (material_id == 1284) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.74, 0.58, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1285) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.76, 0.64, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1286) {
                                            if (material_id == 1286) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.62, LinearRemap(builtin_luma, 48.9, 142.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1287) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 100.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1291) {
                                    if (material_id <= 1289) {
                                        if (material_id <= 1288) {
                                            if (material_id == 1288) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 71.2, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1289) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 75.3, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1290) {
                                            if (material_id == 1290) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1291) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1293) {
                                        if (material_id <= 1292) {
                                            if (material_id == 1292) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 52.3, 241.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1293) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 52.3, 116.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1294) {
                                            if (material_id == 1294) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.78, 0.62, LinearRemap(builtin_luma, 26.3, 204.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1295) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.74, LinearRemap(builtin_luma, 26.3, 60.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1303) {
                                if (material_id <= 1299) {
                                    if (material_id <= 1297) {
                                        if (material_id <= 1296) {
                                            if (material_id == 1296) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 42.0, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1297) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1298) {
                                            if (material_id == 1298) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 26.1, 84.5)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1299) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 26.1, 68.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1301) {
                                        if (material_id <= 1300) {
                                            if (material_id == 1300) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 41.6, 134.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1301) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 41.6, 118.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1302) {
                                            if (material_id == 1302) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 104.4, 163.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1303) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 77.6, 102.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1307) {
                                    if (material_id <= 1305) {
                                        if (material_id <= 1304) {
                                            if (material_id == 1304) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 143.3, 194.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1305) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 112.8, 151.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1306) {
                                            if (material_id == 1306) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 92.8, 117.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1307) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 39.3, 65.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1309) {
                                        if (material_id <= 1308) {
                                            if (material_id == 1308) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 200.6, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1309) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 140.9, 198.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1310) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 42.0, 76.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1325) {
                            if (material_id <= 1318) {
                                if (material_id <= 1314) {
                                    if (material_id <= 1312) {
                                        if (material_id <= 1311) {
                                            if (material_id == 1311) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 58.7, 90.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1312) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 83.6, 145.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1313) {
                                            if (material_id == 1313) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.3, 160.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1314) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 61.8, 105.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1316) {
                                        if (material_id <= 1315) {
                                            if (material_id == 1315) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 140.0, 201.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1316) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 75.6, 149.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1317) {
                                            if (material_id == 1317) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.6, 123.7)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1318) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 28.2, 59.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1322) {
                                    if (material_id <= 1320) {
                                        if (material_id <= 1319) {
                                            if (material_id == 1319) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 181.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1320) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 147.9, 207.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1321) {
                                            if (material_id == 1321) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 42.0, 88.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1322) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 38.1, 79.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1324) {
                                        if (material_id <= 1323) {
                                            if (material_id == 1323) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 47.5, 124.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1324) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1325) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 54.5, 118.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1333) {
                                if (material_id <= 1329) {
                                    if (material_id <= 1327) {
                                        if (material_id <= 1326) {
                                            if (material_id == 1326) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 140.0, 246.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1327) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1328) {
                                            if (material_id == 1328) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1329) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 28.2, 79.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1331) {
                                        if (material_id <= 1330) {
                                            if (material_id == 1330) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1331) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1332) {
                                            if (material_id == 1332) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1333) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1383) {
                                    if (material_id <= 1358) {
                                        if (material_id <= 1334) {
                                            if (material_id == 1334) {
                                                vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                                return vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1358) {
                                                return vec4(0.45, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id <= 1359) {
                                            if (material_id == 1359) {
                                                return vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1383) {
                                                return vec4(0.97, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 1386) {
                                        if (material_id <= 1384) {
                                            if (material_id == 1384) {
                                                return vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        } else {
                                            if (material_id == 1386) {
                                                return vec4(0.6, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 1387) {
                                            return vec4(0.3, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                } else {
                    if (material_id <= 1872) {
                        if (material_id <= 1858) {
                            if (material_id <= 1839) {
                                if (material_id <= 1811) {
                                    if (material_id <= 1801) {
                                        if (material_id == 1801) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.r - builtin_rgb.g >= 120.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                            }
                                            if (builtin_rgb.b - builtin_rgb.r >= 80.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                            }
                                            if (builtin_luma >= 140.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1811) {
                                            return vec4(0.3, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1839) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma >= 120.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1856) {
                                    if (material_id <= 1845) {
                                        if (material_id == 1845) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if (builtin_chroma >= 150.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1856) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                                return vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                                return vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                            return vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1858) {
                                        return vec4(0.35, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1869) {
                                if (material_id <= 1865) {
                                    if (material_id <= 1861) {
                                        if (material_id == 1861) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            if (builtin_rgb.r - builtin_rgb.g >= 50.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1865) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 150.0) {
                                                return vec4(0.2, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1869) {
                                        return vec4(0.6, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1871) {
                                    if (material_id <= 1870) {
                                        if (material_id == 1870) {
                                            return vec4(0.4, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1871) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if (builtin_chroma >= 120.0) {
                                                return vec4(0.55, BuiltinDielectricSelector(10.0), 0.75, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1872) {
                                        return vec4(0.55, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1881) {
                            if (material_id <= 1877) {
                                if (material_id <= 1876) {
                                    if (material_id <= 1875) {
                                        if (material_id == 1875) {
                                            return vec4(0.85, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1876) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1877) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        return vec4(0.45, 1.0, 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1879) {
                                    if (material_id <= 1878) {
                                        if (material_id == 1878) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 110.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                            }
                                            return vec4(0.45, 1.0, 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1879) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            if (builtin_rgb.g >= 170.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                            }
                                            if (builtin_rgb.r - builtin_rgb.g >= 60.0) {
                                                return vec4(0.35, 1.0, 0.0, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1881) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1890) {
                                if (material_id <= 1887) {
                                    if (material_id <= 1884) {
                                        if (material_id == 1884) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.72, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1887) {
                                            vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                return vec4(0.9, BuiltinDielectricSelector(10.0), 0.48, 0.0);
                                            }
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1890) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        if (builtin_luma >= 180.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), 0.24, 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 1904) {
                                    if (material_id == 1904) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                        }
                                        if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 1933) {
                                        vec3 builtin_rgb = BuiltinAtlasRGB(atlas, atlas_uv);
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                        }
                                        if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                            return vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                        }
                                        return vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                    return vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                }
            }
        }
    }
#endif // defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
}
#endif // defined(BUILTIN_PBR_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE)

#endif // LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL
