#ifndef LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

#include "/lib/contract/settings.glsl"
#include "/lib/core/math_scalar.glsl"
#include "/lib/color/color_conversion.glsl"
#include "/lib/material/builtin_pbr_common.glsl"

// Plant SSS prior for No PBR and oldPBR fallback.
float BuiltinPlantPriorByte(int material_id) {
    if (material_id < 257 || material_id > 413) return 0.0;
    if (material_id <= 333) {
        if (material_id <= 293) {
            if (material_id <= 273) {
                if (material_id <= 265) {
                    if (material_id <= 261) {
                        if (material_id <= 257) {
                            if (material_id == 257) return 122.0;
                        } else {
                            if (material_id == 261) return 122.0;
                        }
                    } else {
                        if (material_id == 265) return 122.0;
                    }
                } else {
                    if (material_id <= 269) {
                        if (material_id == 269) return 132.0;
                    } else {
                        if (material_id == 273) return 132.0;
                    }
                }
            } else {
                if (material_id <= 285) {
                    if (material_id <= 281) {
                        if (material_id <= 277) {
                            if (material_id == 277) return 132.0;
                        } else {
                            if (material_id == 281) return 71.0;
                        }
                    } else {
                        if (material_id == 285) return 132.0;
                    }
                } else {
                    if (material_id <= 289) {
                        if (material_id == 289) return 113.0;
                    } else {
                        if (material_id == 293) return 113.0;
                    }
                }
            }
        } else {
            if (material_id <= 313) {
                if (material_id <= 305) {
                    if (material_id <= 301) {
                        if (material_id <= 297) {
                            if (material_id == 297) return 113.0;
                        } else {
                            if (material_id == 301) return 113.0;
                        }
                    } else {
                        if (material_id == 305) return 113.0;
                    }
                } else {
                    if (material_id <= 309) {
                        if (material_id == 309) return 113.0;
                    } else {
                        if (material_id == 313) return 113.0;
                    }
                }
            } else {
                if (material_id <= 325) {
                    if (material_id <= 321) {
                        if (material_id <= 317) {
                            if (material_id == 317) return 103.0;
                        } else {
                            if (material_id == 321) return 113.0;
                        }
                    } else {
                        if (material_id == 325) return 113.0;
                    }
                } else {
                    if (material_id <= 329) {
                        if (material_id == 329) return 122.0;
                    } else {
                        if (material_id == 333) return 122.0;
                    }
                }
            }
        }
    } else {
        if (material_id <= 373) {
            if (material_id <= 353) {
                if (material_id <= 345) {
                    if (material_id <= 341) {
                        if (material_id <= 337) {
                            if (material_id == 337) return 122.0;
                        } else {
                            if (material_id == 341) return 122.0;
                        }
                    } else {
                        if (material_id == 345) return 122.0;
                    }
                } else {
                    if (material_id <= 349) {
                        if (material_id == 349) return 103.0;
                    } else {
                        if (material_id == 353) return 103.0;
                    }
                }
            } else {
                if (material_id <= 365) {
                    if (material_id <= 361) {
                        if (material_id <= 357) {
                            if (material_id == 357) return 103.0;
                        } else {
                            if (material_id == 361) return 103.0;
                        }
                    } else {
                        if (material_id == 365) return 132.0;
                    }
                } else {
                    if (material_id <= 369) {
                        if (material_id == 369) return 113.0;
                    } else {
                        if (material_id == 373) return 103.0;
                    }
                }
            }
        } else {
            if (material_id <= 393) {
                if (material_id <= 385) {
                    if (material_id <= 381) {
                        if (material_id <= 377) {
                            if (material_id == 377) return 122.0;
                        } else {
                            if (material_id == 381) return 122.0;
                        }
                    } else {
                        if (material_id == 385) return 122.0;
                    }
                } else {
                    if (material_id <= 389) {
                        if (material_id == 389) return 103.0;
                    } else {
                        if (material_id == 393) return 84.0;
                    }
                }
            } else {
                if (material_id <= 405) {
                    if (material_id <= 401) {
                        if (material_id <= 397) {
                            if (material_id == 397) return 76.0;
                        } else {
                            if (material_id == 401) return 76.0;
                        }
                    } else {
                        if (material_id == 405) return 76.0;
                    }
                } else {
                    if (material_id <= 409) {
                        if (material_id == 409) return 69.0;
                    } else {
                        if (material_id == 413) return 84.0;
                    }
                }
            }
        }
    }
    return 0.0;
}

#if defined(BUILTIN_PBR_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE)
// One compiled variant per terrain entry; the macro split precedes any ID comparison.
vec4 ResolveBuiltinTerrainMaterial(int material_id, vec3 albedo_srgb) {
    vec4 builtin_material = vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BuiltinDielectricSelector(10.0), 0.0, 0.0);
#if defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    if (material_id <= 511) {
        if (material_id > 256) {
            if (material_id <= 337) {
                if (material_id <= 297) {
                    if (material_id <= 277) {
                        if (material_id <= 265) {
                            if (material_id <= 261) {
                                if (material_id <= 257) {
                                    if (material_id == 257) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 230.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 261) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 220.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 265) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 160.0);
                                }
                            }
                        } else {
                            if (material_id <= 273) {
                                if (material_id <= 269) {
                                    if (material_id == 269) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                } else {
                                    if (material_id == 273) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            } else {
                                if (material_id == 277) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 289) {
                            if (material_id <= 285) {
                                if (material_id <= 281) {
                                    if (material_id == 281) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.88, 0.7, LinearRemap(builtin_value, 120.0, 210.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 285) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 289) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 293) {
                                if (material_id == 293) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            } else {
                                if (material_id == 297) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 317) {
                        if (material_id <= 309) {
                            if (material_id <= 305) {
                                if (material_id <= 301) {
                                    if (material_id == 301) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 305) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 309) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 313) {
                                if (material_id == 313) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            } else {
                                if (material_id == 317) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_value >= 150.0) {
                                        builtin_material = vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.25, 130.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.0, 130.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 329) {
                            if (material_id <= 325) {
                                if (material_id <= 321) {
                                    if (material_id == 321) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 325) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 329) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 80.0, 215.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 333) {
                                if (material_id == 333) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.r - builtin_rgb.g >= 15.0) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 337) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    builtin_material = vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 381) {
                    if (material_id <= 361) {
                        if (material_id <= 349) {
                            if (material_id <= 345) {
                                if (material_id <= 341) {
                                    if (material_id == 341) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 345) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 349) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 110.0) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 357) {
                                if (material_id <= 353) {
                                    if (material_id == 353) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 357) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 361) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 373) {
                            if (material_id <= 369) {
                                if (material_id <= 365) {
                                    if (material_id == 365) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                    }
                                } else {
                                    if (material_id == 369) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 373) {
                                    builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 377) {
                                if (material_id == 377) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r - builtin_rgb.g >= 60.0 && builtin_rgb.g >= 80.0 && builtin_rgb.b >= 20.0)) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 120.0, 250.0)), BuiltinDielectricSelector(10.0), 0.6, 160.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_value, 60.0, 150.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 381) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 401) {
                        if (material_id <= 393) {
                            if (material_id <= 389) {
                                if (material_id <= 385) {
                                    if (material_id == 385) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 389) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 393) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 397) {
                                if (material_id == 397) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            } else {
                                if (material_id == 401) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 75.0, 135.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 413) {
                            if (material_id <= 409) {
                                if (material_id <= 405) {
                                    if (material_id == 405) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.55, 70.0);
                                        } else {
                                            builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 409) {
                                        builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 413) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma <= 20.0) {
                                        builtin_material = vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 417) {
                                if (material_id == 417) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 421) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    } else {
        if (material_id <= 1023) {
            if (material_id <= 767) {
                if (material_id <= 553) {
                    if (material_id <= 513) {
                        if (material_id == 513) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_luma = Rec709Luminance(builtin_rgb);
                            if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                                builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id == 553) {
                            builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                        }
                    }
                } else {
                    if (material_id == 625) {
                        vec3 builtin_rgb = albedo_srgb * 255.0;
                        float builtin_luma = Rec709Luminance(builtin_rgb);
                        if (builtin_luma >= 180.0) {
                            builtin_material = vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                        } else {
                            builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                        }
                    }
                }
            } else {
                if (material_id <= 849) {
                    if (material_id <= 833) {
                        if (material_id <= 817) {
                            if (material_id <= 777) {
                                if (material_id == 777) {
                                    builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                }
                            } else {
                                if (material_id == 817) {
                                    builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.1, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 833) {
                                builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id <= 845) {
                            if (material_id <= 841) {
                                if (material_id == 841) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                    } else {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 845) {
                                    builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 849) {
                                builtin_material = vec4(0.2, 1.0, 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 861) {
                        if (material_id <= 857) {
                            if (material_id <= 853) {
                                if (material_id == 853) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 857) {
                                    builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 861) {
                                builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id <= 869) {
                            if (material_id == 869) {
                                builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.27, 0.0);
                            }
                        } else {
                            if (material_id == 873) {
                                builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.33, 0.0);
                            }
                        }
                    }
                }
            }
        } else {
            if (material_id <= 1279) {
                if (material_id <= 1229) {
                    if (material_id <= 1213) {
                        if (material_id <= 1201) {
                            if (material_id == 1201) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id == 1213) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id <= 1217) {
                            if (material_id == 1217) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id == 1229) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 1237) {
                        if (material_id <= 1233) {
                            if (material_id == 1233) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id == 1237) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id <= 1241) {
                            if (material_id == 1241) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id == 1249) {
                                builtin_material = vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 1297) {
                    if (material_id <= 1293) {
                        if (material_id <= 1289) {
                            if (material_id == 1289) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if (builtin_chroma >= 120.0) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                } else {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id == 1293) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if (builtin_chroma >= 150.0) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                } else {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id == 1297) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_luma = Rec709Luminance(builtin_rgb);
                            if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                            } else if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                builtin_material = vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else {
                                builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 1337) {
                        if (material_id == 1337) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_luma = Rec709Luminance(builtin_rgb);
                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                            } else if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                            } else {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id == 1341) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_luma = Rec709Luminance(builtin_rgb);
                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                            } else if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                            } else {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        }
                    }
                }
            }
        }
    }
#elif defined(PROGRAM_GBUFFERS_TERRAIN_SOLID)
    if (material_id <= 511) {
        if (material_id > 256) {
            if (material_id <= 369) {
                if (material_id <= 345) {
                    if (material_id <= 325) {
                        if (material_id <= 321) {
                            if (material_id == 321) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                            }
                        } else {
                            if (material_id == 325) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                            }
                        }
                    } else {
                        if (material_id <= 341) {
                            if (material_id == 341) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                            }
                        } else {
                            if (material_id == 345) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                            }
                        }
                    }
                } else {
                    if (material_id <= 357) {
                        if (material_id <= 353) {
                            if (material_id == 353) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                            }
                        } else {
                            if (material_id == 357) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                            }
                        }
                    } else {
                        if (material_id == 369) {
                            builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                        }
                    }
                }
            } else {
                if (material_id <= 397) {
                    if (material_id <= 389) {
                        if (material_id <= 373) {
                            if (material_id == 373) {
                                builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            }
                        } else {
                            if (material_id == 389) {
                                builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                            }
                        }
                    } else {
                        if (material_id == 397) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                        }
                    }
                } else {
                    if (material_id <= 417) {
                        if (material_id <= 413) {
                            if (material_id == 413) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if (builtin_chroma <= 20.0) {
                                    builtin_material = vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                } else {
                                    builtin_material = vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                                }
                            }
                        } else {
                            if (material_id == 417) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                    builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                } else {
                                    builtin_material = vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id == 421) {
                            vec3 builtin_rgb = albedo_srgb * 255.0;
                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                            if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                            } else if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                            } else {
                                builtin_material = vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                            }
                        }
                    }
                }
            }
        }
    } else {
        if (material_id <= 1023) {
            if (material_id <= 767) {
                if (material_id <= 637) {
                    if (material_id <= 573) {
                        if (material_id <= 541) {
                            if (material_id <= 525) {
                                if (material_id <= 517) {
                                    if (material_id <= 513) {
                                        if (material_id == 513) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                                                builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 517) {
                                            builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 521) {
                                        if (material_id == 521) {
                                            builtin_material = vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 525) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 533) {
                                    if (material_id <= 529) {
                                        if (material_id == 529) {
                                            builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 533) {
                                            builtin_material = vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 537) {
                                        if (material_id == 537) {
                                            builtin_material = vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 541) {
                                            builtin_material = vec4(0.38, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 557) {
                                if (material_id <= 549) {
                                    if (material_id <= 545) {
                                        if (material_id == 545) {
                                            builtin_material = vec4(0.16, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 549) {
                                            builtin_material = vec4(0.31, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 553) {
                                        if (material_id == 553) {
                                            builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    } else {
                                        if (material_id == 557) {
                                            builtin_material = vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 565) {
                                    if (material_id <= 561) {
                                        if (material_id == 561) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    } else {
                                        if (material_id == 565) {
                                            builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 569) {
                                        if (material_id == 569) {
                                            builtin_material = vec4(0.3, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 573) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 605) {
                            if (material_id <= 589) {
                                if (material_id <= 581) {
                                    if (material_id <= 577) {
                                        if (material_id == 577) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 581) {
                                            builtin_material = vec4(0.74, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 585) {
                                        if (material_id == 585) {
                                            builtin_material = vec4(0.79, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 589) {
                                            builtin_material = vec4(0.22, BuiltinDielectricSelector(12.0), 0.0, 92.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 597) {
                                    if (material_id <= 593) {
                                        if (material_id == 593) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                        }
                                    } else {
                                        if (material_id == 597) {
                                            builtin_material = vec4(0.1, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 601) {
                                        if (material_id == 601) {
                                            builtin_material = vec4(0.09, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                        }
                                    } else {
                                        if (material_id == 605) {
                                            builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 621) {
                                if (material_id <= 613) {
                                    if (material_id <= 609) {
                                        if (material_id == 609) {
                                            builtin_material = vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 613) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.r - builtin_rgb.b <= 40.0) {
                                                builtin_material = vec4(0.66, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 617) {
                                        if (material_id == 617) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r <= -55.0) {
                                                builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 621) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 5.0) {
                                                builtin_material = vec4(0.58, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 629) {
                                    if (material_id <= 625) {
                                        if (material_id == 625) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                builtin_material = vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 629) {
                                            builtin_material = vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 633) {
                                        if (material_id == 633) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma <= 80.0) {
                                                builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 637) {
                                            builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 701) {
                        if (material_id <= 669) {
                            if (material_id <= 653) {
                                if (material_id <= 645) {
                                    if (material_id <= 641) {
                                        if (material_id == 641) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 645) {
                                            builtin_material = vec4(0.84, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 649) {
                                        if (material_id == 649) {
                                            builtin_material = vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 653) {
                                            builtin_material = vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 661) {
                                    if (material_id <= 657) {
                                        if (material_id == 657) {
                                            builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 661) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 665) {
                                        if (material_id == 665) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 669) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 685) {
                                if (material_id <= 677) {
                                    if (material_id <= 673) {
                                        if (material_id == 673) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 677) {
                                            builtin_material = vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 681) {
                                        if (material_id == 681) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 685) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 693) {
                                    if (material_id <= 689) {
                                        if (material_id == 689) {
                                            builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 693) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 697) {
                                        if (material_id == 697) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 701) {
                                            builtin_material = vec4(0.69, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 733) {
                            if (material_id <= 717) {
                                if (material_id <= 709) {
                                    if (material_id <= 705) {
                                        if (material_id == 705) {
                                            builtin_material = vec4(0.81, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 709) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.67, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 713) {
                                        if (material_id == 713) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 717) {
                                            builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 725) {
                                    if (material_id <= 721) {
                                        if (material_id == 721) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 725) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 729) {
                                        if (material_id == 729) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 733) {
                                            builtin_material = vec4(0.4, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 749) {
                                if (material_id <= 741) {
                                    if (material_id <= 737) {
                                        if (material_id == 737) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 741) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 745) {
                                        if (material_id == 745) {
                                            builtin_material = vec4(0.32, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 749) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 757) {
                                    if (material_id <= 753) {
                                        if (material_id == 753) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 757) {
                                            builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 761) {
                                        builtin_material = vec4(0.59, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 813) {
                    if (material_id <= 789) {
                        if (material_id <= 777) {
                            if (material_id <= 773) {
                                if (material_id <= 769) {
                                    if (material_id == 769) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.g - builtin_rgb.b >= 40.0) {
                                            builtin_material = vec4(0.4, 1.0, 0.0, 0.0);
                                        } else {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 773) {
                                        builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 777) {
                                    builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 785) {
                                if (material_id <= 781) {
                                    if (material_id == 781) {
                                        builtin_material = vec4(0.25, 1.0, 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 785) {
                                        builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 789) {
                                    builtin_material = vec4(0.65, 1.0, 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 801) {
                            if (material_id <= 797) {
                                if (material_id <= 793) {
                                    if (material_id == 793) {
                                        builtin_material = vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 797) {
                                        builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 801) {
                                    builtin_material = vec4(0.05, BuiltinDielectricSelector(44.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 809) {
                                if (material_id <= 805) {
                                    if (material_id == 805) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 809) {
                                        builtin_material = vec4(0.25, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 813) {
                                    builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 841) {
                        if (material_id <= 829) {
                            if (material_id <= 825) {
                                if (material_id <= 821) {
                                    if (material_id == 821) {
                                        builtin_material = vec4(0.08, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 825) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 829) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 60.0) {
                                        builtin_material = vec4(0.25, BuiltinDielectricSelector(10.0), 0.67, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 837) {
                                if (material_id <= 833) {
                                    if (material_id == 833) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 837) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.r - builtin_rgb.g <= -65.0) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.4, 0.0);
                                        } else {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id == 841) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                    } else {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 853) {
                            if (material_id <= 849) {
                                if (material_id <= 845) {
                                    if (material_id == 845) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 849) {
                                        builtin_material = vec4(0.2, 1.0, 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 853) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 861) {
                                if (material_id <= 857) {
                                    if (material_id == 857) {
                                        builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 861) {
                                        builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 865) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    builtin_material = vec4(mix(0.6, 0.48, LinearRemap(builtin_luma, 56.0, 90.0)), 1.0, 0.0, 0.0);
                                }
                            }
                        }
                    }
                }
            }
        } else {
            if (material_id <= 1279) {
                if (material_id <= 1145) {
                    if (material_id <= 1085) {
                        if (material_id <= 1053) {
                            if (material_id <= 1037) {
                                if (material_id <= 1029) {
                                    if (material_id <= 1025) {
                                        if (material_id == 1025) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 44.4, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1029) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 44.4, 123.4)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1033) {
                                        if (material_id == 1033) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.62, LinearRemap(builtin_luma, 26.1, 101.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1037) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.9, 0.82, LinearRemap(builtin_luma, 26.1, 61.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1045) {
                                    if (material_id <= 1041) {
                                        if (material_id == 1041) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.74, 0.58, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1045) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.76, 0.64, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1049) {
                                        if (material_id == 1049) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.62, LinearRemap(builtin_luma, 48.9, 142.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1053) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 100.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1069) {
                                if (material_id <= 1061) {
                                    if (material_id <= 1057) {
                                        if (material_id == 1057) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 71.2, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1061) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 75.3, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1065) {
                                        if (material_id == 1065) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1069) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1077) {
                                    if (material_id <= 1073) {
                                        if (material_id == 1073) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 52.3, 241.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1077) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 52.3, 116.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1081) {
                                        if (material_id == 1081) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.78, 0.62, LinearRemap(builtin_luma, 26.3, 204.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1085) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.74, LinearRemap(builtin_luma, 26.3, 60.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1117) {
                            if (material_id <= 1101) {
                                if (material_id <= 1093) {
                                    if (material_id <= 1089) {
                                        if (material_id == 1089) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 42.0, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1093) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1097) {
                                        if (material_id == 1097) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 26.1, 84.5)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1101) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 26.1, 68.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1109) {
                                    if (material_id <= 1105) {
                                        if (material_id == 1105) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 41.6, 134.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1109) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 41.6, 118.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1113) {
                                        if (material_id == 1113) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 104.4, 163.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1117) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 77.6, 102.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1133) {
                                if (material_id <= 1125) {
                                    if (material_id <= 1121) {
                                        if (material_id == 1121) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 143.3, 194.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1125) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 112.8, 151.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1129) {
                                        if (material_id == 1129) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 92.8, 117.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1133) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 39.3, 65.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1141) {
                                    if (material_id <= 1137) {
                                        if (material_id == 1137) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 200.6, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1141) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 140.9, 198.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1145) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 42.0, 76.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1205) {
                        if (material_id <= 1177) {
                            if (material_id <= 1161) {
                                if (material_id <= 1153) {
                                    if (material_id <= 1149) {
                                        if (material_id == 1149) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 58.7, 90.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1153) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 83.6, 145.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1157) {
                                        if (material_id == 1157) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.3, 160.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1161) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 61.8, 105.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1169) {
                                    if (material_id <= 1165) {
                                        if (material_id == 1165) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 140.0, 201.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1169) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 75.6, 149.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1173) {
                                        if (material_id == 1173) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.6, 123.7)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1177) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 28.2, 59.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1193) {
                                if (material_id <= 1185) {
                                    if (material_id <= 1181) {
                                        if (material_id == 1181) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 181.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1185) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 147.9, 207.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1189) {
                                        if (material_id == 1189) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 42.0, 88.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1193) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 38.1, 79.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1201) {
                                    if (material_id <= 1197) {
                                        if (material_id == 1197) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 47.5, 124.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1201) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1205) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 54.5, 118.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1237) {
                            if (material_id <= 1221) {
                                if (material_id <= 1213) {
                                    if (material_id <= 1209) {
                                        if (material_id == 1209) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 140.0, 246.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1213) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1217) {
                                        if (material_id == 1217) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1221) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 28.2, 79.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1229) {
                                    if (material_id <= 1225) {
                                        if (material_id == 1225) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1229) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1233) {
                                        if (material_id == 1233) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1237) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1253) {
                                if (material_id <= 1245) {
                                    if (material_id <= 1241) {
                                        if (material_id == 1241) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1245) {
                                            builtin_material = vec4(0.45, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1249) {
                                        if (material_id == 1249) {
                                            builtin_material = vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1253) {
                                            builtin_material = vec4(0.97, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1261) {
                                    if (material_id <= 1257) {
                                        if (material_id == 1257) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1261) {
                                            builtin_material = vec4(0.6, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1265) {
                                        builtin_material = vec4(0.3, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 1309) {
                    if (material_id <= 1293) {
                        if (material_id <= 1285) {
                            if (material_id <= 1281) {
                                if (material_id == 1281) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.r - builtin_rgb.g >= 120.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                    } else if (builtin_rgb.b - builtin_rgb.r >= 80.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                    } else if (builtin_luma >= 140.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1285) {
                                    builtin_material = vec4(0.3, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1289) {
                                if (material_id == 1289) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 120.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1293) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 150.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1301) {
                            if (material_id <= 1297) {
                                if (material_id == 1297) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                        builtin_material = vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1301) {
                                    builtin_material = vec4(0.35, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1305) {
                                if (material_id == 1305) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.r - builtin_rgb.g >= 50.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1309) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 150.0) {
                                        builtin_material = vec4(0.2, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1325) {
                        if (material_id <= 1317) {
                            if (material_id <= 1313) {
                                if (material_id == 1313) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1317) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1321) {
                                if (material_id == 1321) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1325) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1333) {
                            if (material_id <= 1329) {
                                if (material_id == 1329) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1333) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 180.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id == 1337) {
                                vec3 builtin_rgb = albedo_srgb * 255.0;
                                float builtin_luma = Rec709Luminance(builtin_rgb);
                                float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                } else if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                } else {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
#else
    if (material_id <= 511) {
        if (material_id > 256) {
            if (material_id <= 337) {
                if (material_id <= 297) {
                    if (material_id <= 277) {
                        if (material_id <= 265) {
                            if (material_id <= 261) {
                                if (material_id <= 257) {
                                    if (material_id == 257) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 230.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 261) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 220.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 265) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 160.0);
                                }
                            }
                        } else {
                            if (material_id <= 273) {
                                if (material_id <= 269) {
                                    if (material_id == 269) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                } else {
                                    if (material_id == 273) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                    }
                                }
                            } else {
                                if (material_id == 277) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 180.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 289) {
                            if (material_id <= 285) {
                                if (material_id <= 281) {
                                    if (material_id == 281) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.88, 0.7, LinearRemap(builtin_value, 120.0, 210.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 285) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 289) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 90.0, 250.0)), BuiltinDielectricSelector(9.0), 0.0, 190.0);
                                }
                            }
                        } else {
                            if (material_id <= 293) {
                                if (material_id == 293) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            } else {
                                if (material_id == 297) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 317) {
                        if (material_id <= 309) {
                            if (material_id <= 305) {
                                if (material_id <= 301) {
                                    if (material_id == 301) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 305) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 309) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 313) {
                                if (material_id == 313) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            } else {
                                if (material_id == 317) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_value >= 150.0) {
                                        builtin_material = vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.25, 130.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.64, LinearRemap(builtin_value, 60.0, 130.0)), BuiltinDielectricSelector(10.0), 0.0, 130.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 329) {
                            if (material_id <= 325) {
                                if (material_id <= 321) {
                                    if (material_id == 321) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 325) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 329) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 80.0, 215.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 333) {
                                if (material_id == 333) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.r - builtin_rgb.g >= 15.0) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 337) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    builtin_material = vec4(mix(0.82, 0.94, LinearRemap(builtin_rgb.r - builtin_rgb.b, -20.0, 220.0)), BuiltinDielectricSelector(10.0), 0.0, 190.0);
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 381) {
                    if (material_id <= 361) {
                        if (material_id <= 349) {
                            if (material_id <= 345) {
                                if (material_id <= 341) {
                                    if (material_id == 341) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                } else {
                                    if (material_id == 345) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.8, 0.58, LinearRemap(builtin_value, 50.0, 260.0)), BuiltinDielectricSelector(10.0), 0.0, 150.0);
                                    }
                                }
                            } else {
                                if (material_id == 349) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 110.0) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 357) {
                                if (material_id <= 353) {
                                    if (material_id == 353) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 357) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 361) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 60.0, 200.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 373) {
                            if (material_id <= 369) {
                                if (material_id <= 365) {
                                    if (material_id == 365) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        builtin_material = vec4(mix(0.78, 0.6, LinearRemap(builtin_value, 70.0, 145.0)), BuiltinDielectricSelector(10.0), 0.0, 140.0);
                                    }
                                } else {
                                    if (material_id == 369) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 373) {
                                    builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 377) {
                                if (material_id == 377) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r - builtin_rgb.g >= 60.0 && builtin_rgb.g >= 80.0 && builtin_rgb.b >= 20.0)) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 120.0, 250.0)), BuiltinDielectricSelector(10.0), 0.6, 160.0);
                                    } else {
                                        builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_value, 60.0, 150.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 381) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 20.0, 145.0)), BuiltinDielectricSelector(9.0), 0.0, 160.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 401) {
                        if (material_id <= 393) {
                            if (material_id <= 389) {
                                if (material_id <= 385) {
                                    if (material_id == 385) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                } else {
                                    if (material_id == 389) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 393) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 170.0);
                                }
                            }
                        } else {
                            if (material_id <= 397) {
                                if (material_id == 397) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 160.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            } else {
                                if (material_id == 401) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 75.0, 135.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 413) {
                            if (material_id <= 409) {
                                if (material_id <= 405) {
                                    if (material_id == 405) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_value >= 150.0) {
                                            builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.55, 70.0);
                                        } else {
                                            builtin_material = vec4(mix(0.88, 0.72, LinearRemap(builtin_value, 70.0, 175.0)), BuiltinDielectricSelector(10.0), 0.0, 70.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 409) {
                                        builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 413) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma <= 20.0) {
                                        builtin_material = vec4(0.86, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.72, 0.58, LinearRemap(builtin_value, 30.0, 225.0)), BuiltinDielectricSelector(10.0), 0.0, 90.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 417) {
                                if (material_id == 417) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(mix(0.8, 0.55, LinearRemap(builtin_value, 80.0, 240.0)), BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 421) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if ((builtin_rgb.r <= 140.0 && builtin_rgb.g <= 80.0 && builtin_rgb.b <= 62.0 && builtin_rgb.r - builtin_rgb.g >= 44.0 && builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_rgb.g - builtin_rgb.b <= 19.0)) {
                                        builtin_material = vec4(0.765, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else if ((((builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g <= -48.0) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r <= 37.5) || (builtin_rgb.b >= 15.5 && builtin_value <= 190.5 && builtin_rgb.b - builtin_rgb.r >= -72.5 && builtin_rgb.r - builtin_rgb.g >= -47.5 && builtin_rgb.g - builtin_rgb.r >= 37.5 && builtin_rgb.r - builtin_rgb.b >= 61.5)) && builtin_rgb.g - builtin_rgb.r >= 8.0)) {
                                        builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_value, 85.0, 185.0)), BuiltinDielectricSelector(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(9.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    } else {
        if (material_id <= 1023) {
            if (material_id <= 767) {
                if (material_id <= 637) {
                    if (material_id <= 573) {
                        if (material_id <= 541) {
                            if (material_id <= 525) {
                                if (material_id <= 517) {
                                    if (material_id <= 513) {
                                        if (material_id == 513) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_rgb.g - builtin_rgb.r >= -22.0) {
                                                builtin_material = vec4(mix(0.82, 0.55, LinearRemap(builtin_luma, 124.0, 180.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 517) {
                                            builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 521) {
                                        if (material_id == 521) {
                                            builtin_material = vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 525) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 533) {
                                    if (material_id <= 529) {
                                        if (material_id == 529) {
                                            builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 533) {
                                            builtin_material = vec4(0.68, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 537) {
                                        if (material_id == 537) {
                                            builtin_material = vec4(0.41, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 541) {
                                            builtin_material = vec4(0.38, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 557) {
                                if (material_id <= 549) {
                                    if (material_id <= 545) {
                                        if (material_id == 545) {
                                            builtin_material = vec4(0.16, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 549) {
                                            builtin_material = vec4(0.31, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 553) {
                                        if (material_id == 553) {
                                            builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    } else {
                                        if (material_id == 557) {
                                            builtin_material = vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 565) {
                                    if (material_id <= 561) {
                                        if (material_id == 561) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 65.0);
                                        }
                                    } else {
                                        if (material_id == 565) {
                                            builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 569) {
                                        if (material_id == 569) {
                                            builtin_material = vec4(0.3, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 573) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 605) {
                            if (material_id <= 589) {
                                if (material_id <= 581) {
                                    if (material_id <= 577) {
                                        if (material_id == 577) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 581) {
                                            builtin_material = vec4(0.74, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 585) {
                                        if (material_id == 585) {
                                            builtin_material = vec4(0.79, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 589) {
                                            builtin_material = vec4(0.22, BuiltinDielectricSelector(12.0), 0.0, 92.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 597) {
                                    if (material_id <= 593) {
                                        if (material_id == 593) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                        }
                                    } else {
                                        if (material_id == 597) {
                                            builtin_material = vec4(0.1, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 601) {
                                        if (material_id == 601) {
                                            builtin_material = vec4(0.09, BuiltinDielectricSelector(5.0), 0.0, 98.0);
                                        }
                                    } else {
                                        if (material_id == 605) {
                                            builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 621) {
                                if (material_id <= 613) {
                                    if (material_id <= 609) {
                                        if (material_id == 609) {
                                            builtin_material = vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 613) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.r - builtin_rgb.b <= 40.0) {
                                                builtin_material = vec4(0.66, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 617) {
                                        if (material_id == 617) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r <= -55.0) {
                                                builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 621) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 5.0) {
                                                builtin_material = vec4(0.58, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 629) {
                                    if (material_id <= 625) {
                                        if (material_id == 625) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma >= 180.0) {
                                                builtin_material = vec4(0.78, BuiltinDielectricSelector(5.0), 0.0, 90.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 629) {
                                            builtin_material = vec4(0.83, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 633) {
                                        if (material_id == 633) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            if (builtin_luma <= 80.0) {
                                                builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.87, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 637) {
                                            builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 701) {
                        if (material_id <= 669) {
                            if (material_id <= 653) {
                                if (material_id <= 645) {
                                    if (material_id <= 641) {
                                        if (material_id == 641) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 645) {
                                            builtin_material = vec4(0.84, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 649) {
                                        if (material_id == 649) {
                                            builtin_material = vec4(0.89, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 653) {
                                            builtin_material = vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 661) {
                                    if (material_id <= 657) {
                                        if (material_id == 657) {
                                            builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 661) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 665) {
                                        if (material_id == 665) {
                                            builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 669) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 685) {
                                if (material_id <= 677) {
                                    if (material_id <= 673) {
                                        if (material_id == 673) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.65, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 677) {
                                            builtin_material = vec4(0.37, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 681) {
                                        if (material_id == 681) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 685) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                builtin_material = vec4(0.82, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 693) {
                                    if (material_id <= 689) {
                                        if (material_id == 689) {
                                            builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 693) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            if (builtin_rgb.g - builtin_rgb.r >= 8.0) {
                                                builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 697) {
                                        if (material_id == 697) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 701) {
                                            builtin_material = vec4(0.69, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 733) {
                            if (material_id <= 717) {
                                if (material_id <= 709) {
                                    if (material_id <= 705) {
                                        if (material_id == 705) {
                                            builtin_material = vec4(0.81, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 709) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.67, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.67, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 713) {
                                        if (material_id == 713) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 717) {
                                            builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 725) {
                                    if (material_id <= 721) {
                                        if (material_id == 721) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 725) {
                                            builtin_material = vec4(0.8, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 729) {
                                        if (material_id == 729) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 733) {
                                            builtin_material = vec4(0.4, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 749) {
                                if (material_id <= 741) {
                                    if (material_id <= 737) {
                                        if (material_id == 737) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 741) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 745) {
                                        if (material_id == 745) {
                                            builtin_material = vec4(0.32, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 749) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                            if ((builtin_chroma >= 68.0 || (builtin_rgb.g - builtin_rgb.b >= 10.0 && builtin_chroma >= 40.0))) {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), BuiltinOreGlow(0.35), 0.0);
                                            } else {
                                                builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 757) {
                                    if (material_id <= 753) {
                                        if (material_id == 753) {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 757) {
                                            builtin_material = vec4(0.61, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 761) {
                                        builtin_material = vec4(0.59, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 821) {
                    if (material_id <= 793) {
                        if (material_id <= 781) {
                            if (material_id <= 773) {
                                if (material_id <= 769) {
                                    if (material_id == 769) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.g - builtin_rgb.b >= 40.0) {
                                            builtin_material = vec4(0.4, 1.0, 0.0, 0.0);
                                        } else {
                                            builtin_material = vec4(0.78, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 773) {
                                        builtin_material = vec4(0.72, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 777) {
                                    if (material_id == 777) {
                                        builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 781) {
                                        builtin_material = vec4(0.25, 1.0, 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 789) {
                                if (material_id <= 785) {
                                    if (material_id == 785) {
                                        builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 789) {
                                        builtin_material = vec4(0.65, 1.0, 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 793) {
                                    builtin_material = vec4(0.85, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 809) {
                            if (material_id <= 801) {
                                if (material_id <= 797) {
                                    if (material_id == 797) {
                                        builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 801) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(44.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id <= 805) {
                                    if (material_id == 805) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 809) {
                                        builtin_material = vec4(0.25, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 817) {
                                if (material_id <= 813) {
                                    if (material_id == 813) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 817) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.1, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 821) {
                                    builtin_material = vec4(0.08, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 849) {
                        if (material_id <= 837) {
                            if (material_id <= 829) {
                                if (material_id <= 825) {
                                    if (material_id == 825) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 829) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                        if (builtin_chroma >= 60.0) {
                                            builtin_material = vec4(0.25, BuiltinDielectricSelector(10.0), 0.67, 0.0);
                                        } else {
                                            builtin_material = vec4(mix(0.3, 0.08, LinearRemap(builtin_luma, 0.0, 47.0)), BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 833) {
                                    if (material_id == 833) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 837) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.r - builtin_rgb.g <= -65.0) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.4, 0.0);
                                        } else {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 845) {
                                if (material_id <= 841) {
                                    if (material_id == 841) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.r - builtin_rgb.g <= -70.0) {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.3, 0.0);
                                        } else {
                                            builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 845) {
                                        builtin_material = vec4(0.7, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 849) {
                                    builtin_material = vec4(0.2, 1.0, 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 861) {
                            if (material_id <= 857) {
                                if (material_id <= 853) {
                                    if (material_id == 853) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        if (builtin_rgb.g - builtin_rgb.r >= 20.0) {
                                            builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        } else {
                                            builtin_material = vec4(0.35, 1.0, 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 857) {
                                        builtin_material = vec4(0.6, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 861) {
                                    builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 869) {
                                if (material_id <= 865) {
                                    if (material_id == 865) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.6, 0.48, LinearRemap(builtin_luma, 56.0, 90.0)), 1.0, 0.0, 0.0);
                                    }
                                } else {
                                    if (material_id == 869) {
                                        builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.27, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 873) {
                                    builtin_material = vec4(0.05, BuiltinDielectricSelector(12.0), 0.33, 0.0);
                                }
                            }
                        }
                    }
                }
            }
        } else {
            if (material_id <= 1279) {
                if (material_id <= 1145) {
                    if (material_id <= 1085) {
                        if (material_id <= 1053) {
                            if (material_id <= 1037) {
                                if (material_id <= 1029) {
                                    if (material_id <= 1025) {
                                        if (material_id == 1025) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 44.4, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1029) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 44.4, 123.4)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1033) {
                                        if (material_id == 1033) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.62, LinearRemap(builtin_luma, 26.1, 101.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1037) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.9, 0.82, LinearRemap(builtin_luma, 26.1, 61.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1045) {
                                    if (material_id <= 1041) {
                                        if (material_id == 1041) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.74, 0.58, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1045) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.76, 0.64, LinearRemap(builtin_luma, 51.7, 255.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1049) {
                                        if (material_id == 1049) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.62, LinearRemap(builtin_luma, 48.9, 142.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1053) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 100.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1069) {
                                if (material_id <= 1061) {
                                    if (material_id <= 1057) {
                                        if (material_id == 1057) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 71.2, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1061) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 75.3, 133.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1065) {
                                        if (material_id == 1065) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1069) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 32.8, 70.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1077) {
                                    if (material_id <= 1073) {
                                        if (material_id == 1073) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 52.3, 241.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1077) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 52.3, 116.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1081) {
                                        if (material_id == 1081) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.78, 0.62, LinearRemap(builtin_luma, 26.3, 204.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1085) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.74, LinearRemap(builtin_luma, 26.3, 60.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1117) {
                            if (material_id <= 1101) {
                                if (material_id <= 1093) {
                                    if (material_id <= 1089) {
                                        if (material_id == 1089) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 42.0, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1093) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.88, 0.8, LinearRemap(builtin_luma, 48.9, 84.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1097) {
                                        if (material_id == 1097) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.82, 0.62, LinearRemap(builtin_luma, 26.1, 84.5)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1101) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.86, 0.78, LinearRemap(builtin_luma, 26.1, 68.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1109) {
                                    if (material_id <= 1105) {
                                        if (material_id == 1105) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.8, 0.62, LinearRemap(builtin_luma, 41.6, 134.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1109) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.84, 0.76, LinearRemap(builtin_luma, 41.6, 118.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1113) {
                                        if (material_id == 1113) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 104.4, 163.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1117) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 77.6, 102.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1133) {
                                if (material_id <= 1125) {
                                    if (material_id <= 1121) {
                                        if (material_id == 1121) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 143.3, 194.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1125) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 112.8, 151.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1129) {
                                        if (material_id == 1129) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 92.8, 117.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1133) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 39.3, 65.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1141) {
                                    if (material_id <= 1137) {
                                        if (material_id == 1137) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 200.6, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1141) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 140.9, 198.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1145) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 42.0, 76.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1205) {
                        if (material_id <= 1177) {
                            if (material_id <= 1161) {
                                if (material_id <= 1153) {
                                    if (material_id <= 1149) {
                                        if (material_id == 1149) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 58.7, 90.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1153) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.44, 0.36, LinearRemap(builtin_luma, 83.6, 145.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1157) {
                                        if (material_id == 1157) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.3, 160.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1161) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 61.8, 105.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1169) {
                                    if (material_id <= 1165) {
                                        if (material_id == 1165) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 140.0, 201.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1169) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 75.6, 149.9)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1173) {
                                        if (material_id == 1173) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 82.6, 123.7)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1177) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 28.2, 59.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1193) {
                                if (material_id <= 1185) {
                                    if (material_id <= 1181) {
                                        if (material_id == 1181) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 181.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1185) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 147.9, 207.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1189) {
                                        if (material_id == 1189) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 42.0, 88.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1193) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 38.1, 79.3)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1201) {
                                    if (material_id <= 1197) {
                                        if (material_id == 1197) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.57, 0.47, LinearRemap(builtin_luma, 47.5, 124.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1201) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 61.0, 151.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1205) {
                                        vec3 builtin_rgb = albedo_srgb * 255.0;
                                        float builtin_luma = Rec709Luminance(builtin_rgb);
                                        builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 54.5, 118.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1237) {
                            if (material_id <= 1221) {
                                if (material_id <= 1213) {
                                    if (material_id <= 1209) {
                                        if (material_id == 1209) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 140.0, 246.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1213) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 75.6, 170.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1217) {
                                        if (material_id == 1217) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 67.4, 134.0)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1221) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 28.2, 79.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1229) {
                                    if (material_id <= 1225) {
                                        if (material_id == 1225) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.0, 251.6)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1229) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 147.9, 216.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1233) {
                                        if (material_id == 1233) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 42.0, 96.2)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1237) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 47.8, 98.8)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1253) {
                                if (material_id <= 1245) {
                                    if (material_id <= 1241) {
                                        if (material_id == 1241) {
                                            vec3 builtin_rgb = albedo_srgb * 255.0;
                                            float builtin_luma = Rec709Luminance(builtin_rgb);
                                            builtin_material = vec4(mix(0.72, 0.62, LinearRemap(builtin_luma, 74.7, 148.1)), BuiltinDielectricSelector(11.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1245) {
                                            builtin_material = vec4(0.45, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id <= 1249) {
                                        if (material_id == 1249) {
                                            builtin_material = vec4(0.25, BuiltinDielectricSelector(14.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1253) {
                                            builtin_material = vec4(0.97, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 1261) {
                                    if (material_id <= 1257) {
                                        if (material_id == 1257) {
                                            builtin_material = vec4(0.75, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                        }
                                    } else {
                                        if (material_id == 1261) {
                                            builtin_material = vec4(0.6, BuiltinDielectricSelector(12.0), 0.0, 0.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 1265) {
                                        builtin_material = vec4(0.3, BuiltinDielectricSelector(13.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 1309) {
                    if (material_id <= 1293) {
                        if (material_id <= 1285) {
                            if (material_id <= 1281) {
                                if (material_id == 1281) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.r - builtin_rgb.g >= 120.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                    } else if (builtin_rgb.b - builtin_rgb.r >= 80.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.6, 0.0);
                                    } else if (builtin_luma >= 140.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1285) {
                                    builtin_material = vec4(0.3, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1289) {
                                if (material_id == 1289) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 120.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1293) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_chroma >= 150.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1301) {
                            if (material_id <= 1297) {
                                if (material_id == 1297) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_rgb.b - builtin_rgb.r >= 70.0) {
                                        builtin_material = vec4(0.5, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else if ((builtin_luma >= 100.0 && builtin_rgb.b - builtin_rgb.r >= 20.0)) {
                                        builtin_material = vec4(0.12, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(0.45, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1301) {
                                    builtin_material = vec4(0.35, BuiltinDielectricSelector(10.0), 0.84, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1305) {
                                if (material_id == 1305) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    if (builtin_rgb.r - builtin_rgb.g >= 50.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1309) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 150.0) {
                                        builtin_material = vec4(0.2, BuiltinDielectricSelector(10.0), 0.42, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1325) {
                        if (material_id <= 1317) {
                            if (material_id <= 1313) {
                                if (material_id == 1313) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1317) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        } else {
                            if (material_id <= 1321) {
                                if (material_id == 1321) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1325) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1333) {
                            if (material_id <= 1329) {
                                if (material_id == 1329) {
                                    builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                }
                            } else {
                                if (material_id == 1333) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    if (builtin_luma >= 180.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.9, 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1337) {
                                if (material_id == 1337) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                    } else if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 1341) {
                                    vec3 builtin_rgb = albedo_srgb * 255.0;
                                    float builtin_luma = Rec709Luminance(builtin_rgb);
                                    float builtin_value = max(max(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    float builtin_chroma = builtin_value - min(min(builtin_rgb.r, builtin_rgb.g), builtin_rgb.b);
                                    if (builtin_rgb.b - builtin_rgb.r >= 40.0) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.2, 0.6, LinearRemap(builtin_luma, 100.0, 255.0)), 0.0);
                                    } else if ((builtin_chroma >= 150.0 || builtin_luma >= 220.0)) {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), mix(0.15, 0.9, LinearRemap(builtin_luma, 80.0, 255.0)), 0.0);
                                    } else {
                                        builtin_material = vec4(0.9, BuiltinDielectricSelector(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
#endif // defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    return builtin_material;
}
#endif // defined(BUILTIN_PBR_ACTIVE) && defined(GBUFFER_TERRAIN_ACTIVE)

#endif // LIB_MATERIAL_BUILTIN_PBR_PROFILES_GLSL
