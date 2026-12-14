#ifndef LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_PROFILES_GLSL
#define LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_PROFILES_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

#include "/lib/contract/settings.glsl"
#include "/lib/material/builtin_pbr/builtin_pbr_common.glsl"
#include "/lib/material/builtin_pbr/builtin_pbr_finishes.glsl"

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
    vec4 builtin_material = vec4(BUILTIN_PBR_DEFAULT_ROUGHNESS, BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
#if defined(PROGRAM_GBUFFERS_TERRAIN_CUTOUT)
    if (material_id <= 511) {
        if (material_id > 256) {
            if (material_id <= 337) {
                if (material_id <= 297) {
                    if (material_id <= 277) {
                        if (material_id <= 265) {
                            if (material_id <= 261) {
                                if (material_id <= 257) {
                                    if (material_id == 257) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 230.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                                } else {
                                    if (material_id == 261) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 220.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                                }
                            } else {
                                if (material_id == 265) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 160.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 160.0); }
                            }
                        } else {
                            if (material_id <= 273) {
                                if (material_id <= 269) {
                                    if (material_id == 269) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                                } else {
                                    if (material_id == 273) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                                }
                            } else {
                                if (material_id == 277) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                            }
                        }
                    } else {
                        if (material_id <= 289) {
                            if (material_id <= 285) {
                                if (material_id <= 281) {
                                    if (material_id == 281) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.7, 120.0, 210.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 285) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 20.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 289) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 90.0, 250.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 190.0); }
                            }
                        } else {
                            if (material_id <= 293) {
                                if (material_id == 293) { builtin_material = BUILTIN_FINISH_048; }
                            } else {
                                if (material_id == 297) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        }
                    }
                } else {
                    if (material_id <= 317) {
                        if (material_id <= 309) {
                            if (material_id <= 305) {
                                if (material_id <= 301) {
                                    if (material_id == 301) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 305) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 309) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        } else {
                            if (material_id <= 313) {
                                if (material_id == 313) { builtin_material = BUILTIN_FINISH_048; }
                            } else {
                                if (material_id == 317) {
                                    if (BuiltinMask01(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.64, 60.0, 130.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.25, 130.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.64, 60.0, 130.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 130.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 329) {
                            if (material_id <= 325) {
                                if (material_id <= 321) {
                                    if (material_id == 321) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                } else {
                                    if (material_id == 325) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 329) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 80.0, 215.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                            }
                        } else {
                            if (material_id <= 333) {
                                if (material_id == 333) {
                                    if (BuiltinMask02(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 337) { builtin_material = vec4(BuiltinRampRB(albedo_srgb, 0.82, 0.94, -20.0, 220.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 190.0); }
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
                                    if (material_id == 341) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                } else {
                                    if (material_id == 345) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 349) {
                                    if (BuiltinMask03(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 200.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_041;
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 357) {
                                if (material_id <= 353) {
                                    if (material_id == 353) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 357) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 361) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 60.0, 200.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                            }
                        }
                    } else {
                        if (material_id <= 373) {
                            if (material_id <= 369) {
                                if (material_id <= 365) {
                                    if (material_id == 365) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.78, 0.6, 70.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 140.0); }
                                } else {
                                    if (material_id == 369) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 373) { builtin_material = BUILTIN_FINISH_040; }
                            }
                        } else {
                            if (material_id <= 377) {
                                if (material_id == 377) {
                                    if (BuiltinMask04(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 120.0, 250.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.6, 160.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.62, 60.0, 150.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 381) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 20.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 160.0); }
                            }
                        }
                    }
                } else {
                    if (material_id <= 401) {
                        if (material_id <= 393) {
                            if (material_id <= 389) {
                                if (material_id <= 385) {
                                    if (material_id == 385) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 389) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 393) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        } else {
                            if (material_id <= 397) {
                                if (material_id == 397) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 160.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0); }
                            } else {
                                if (material_id == 401) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 75.0, 135.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0); }
                            }
                        }
                    } else {
                        if (material_id <= 413) {
                            if (material_id <= 409) {
                                if (material_id <= 405) {
                                    if (material_id == 405) {
                                        if (BuiltinMask05(albedo_srgb)) {
                                            builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 175.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.55, 70.0);
                                        } else {
                                            builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 175.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 409) { builtin_material = BUILTIN_FINISH_032; }
                                }
                            } else {
                                if (material_id == 413) {
                                    if (BuiltinMask06(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_044;
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.72, 0.58, 30.0, 225.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 90.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 417) {
                                if (material_id == 417) {
                                    if (BuiltinMask07(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_036;
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.55, 80.0, 240.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 421) {
                                    if (BuiltinMask07(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_036;
                                    } else if (BuiltinMask08(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_019;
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
                            if (BuiltinMask09(albedo_srgb)) {
                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 124.0, 180.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                            } else {
                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                            }
                        }
                    } else {
                        if (material_id == 553) { builtin_material = BUILTIN_FINISH_026; }
                    }
                } else {
                    if (material_id <= 597) {
                        if (material_id == 597) { builtin_material = BUILTIN_FINISH_003; }
                    } else {
                        if (material_id == 625) {
                            if (BuiltinMask15(albedo_srgb)) {
                                builtin_material = BUILTIN_FINISH_037;
                            } else {
                                builtin_material = BUILTIN_FINISH_045;
                            }
                        }
                    }
                }
            } else {
                if (material_id <= 849) {
                    if (material_id <= 833) {
                        if (material_id <= 817) {
                            if (material_id <= 777) {
                                if (material_id == 777) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 74.0, 230.0), 1.0, 0.0, 0.0); }
                            } else {
                                if (material_id == 817) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.1, 0.0); }
                            }
                        } else {
                            if (material_id == 833) { builtin_material = BUILTIN_FINISH_029; }
                        }
                    } else {
                        if (material_id <= 845) {
                            if (material_id <= 841) {
                                if (material_id == 841) {
                                    if (BuiltinMask22(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_030;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_029;
                                    }
                                }
                            } else {
                                if (material_id == 845) { builtin_material = BUILTIN_FINISH_029; }
                            }
                        } else {
                            if (material_id == 849) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.26, 0.16, 86.0, 149.0), 1.0, 0.0, 0.0); }
                        }
                    }
                } else {
                    if (material_id <= 861) {
                        if (material_id <= 857) {
                            if (material_id <= 853) {
                                if (material_id == 853) {
                                    if (BuiltinMask23(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_020;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_013;
                                    }
                                }
                            } else {
                                if (material_id == 857) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.64, 0.56, 104.0, 168.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                            }
                        } else {
                            if (material_id == 861) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.72, 92.0, 176.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                        }
                    } else {
                        if (material_id <= 869) {
                            if (material_id == 869) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 251.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.27, 0.0); }
                        } else {
                            if (material_id == 873) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.33, 0.0); }
                        }
                    }
                }
            }
        } else {
            if (material_id <= 1279) {
                if (material_id <= 1229) {
                    if (material_id <= 1213) {
                        if (material_id <= 1209) {
                            if (material_id <= 1201) {
                                if (material_id == 1201) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 61.0, 151.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                            } else {
                                if (material_id == 1209) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 140.0, 246.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                            }
                        } else {
                            if (material_id == 1213) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 75.6, 170.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        }
                    } else {
                        if (material_id <= 1217) {
                            if (material_id == 1217) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 67.4, 134.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        } else {
                            if (material_id == 1229) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 147.9, 216.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        }
                    }
                } else {
                    if (material_id <= 1237) {
                        if (material_id <= 1233) {
                            if (material_id == 1233) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 42.0, 96.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        } else {
                            if (material_id == 1237) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 47.8, 98.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        }
                    } else {
                        if (material_id <= 1241) {
                            if (material_id == 1241) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 74.7, 148.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                        } else {
                            if (material_id == 1249) { builtin_material = BUILTIN_FINISH_008; }
                        }
                    }
                }
            } else {
                if (material_id <= 1297) {
                    if (material_id <= 1293) {
                        if (material_id <= 1289) {
                            if (material_id == 1289) {
                                if (BuiltinMask27(albedo_srgb)) {
                                    builtin_material = BUILTIN_FINISH_052;
                                } else {
                                    builtin_material = BUILTIN_FINISH_047;
                                }
                            }
                        } else {
                            if (material_id == 1293) {
                                if (BuiltinMask28(albedo_srgb)) {
                                    builtin_material = BUILTIN_FINISH_052;
                                } else {
                                    builtin_material = BUILTIN_FINISH_047;
                                }
                            }
                        }
                    } else {
                        if (material_id == 1297) {
                            if (BuiltinMask29(albedo_srgb)) {
                                builtin_material = BUILTIN_FINISH_021;
                            } else if (BuiltinMask30(albedo_srgb)) {
                                builtin_material = BUILTIN_FINISH_004;
                            } else {
                                builtin_material = BUILTIN_FINISH_017;
                            }
                        }
                    }
                } else {
                    if (material_id <= 1337) {
                        if (material_id == 1337) {
                            if (BuiltinMask33(albedo_srgb)) {
                                builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.2, 0.6, 100.0, 255.0), 0.0);
                            } else if (BuiltinMask34(albedo_srgb)) {
                                builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.15, 0.9, 80.0, 255.0), 0.0);
                            } else {
                                builtin_material = BUILTIN_FINISH_047;
                            }
                        }
                    } else {
                        if (material_id == 1341) {
                            if (BuiltinMask33(albedo_srgb)) {
                                builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.2, 0.6, 100.0, 255.0), 0.0);
                            } else if (BuiltinMask34(albedo_srgb)) {
                                builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.15, 0.9, 80.0, 255.0), 0.0);
                            } else {
                                builtin_material = BUILTIN_FINISH_047;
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
                            if (material_id == 321) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                        } else {
                            if (material_id == 325) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                        }
                    } else {
                        if (material_id <= 341) {
                            if (material_id == 341) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                        } else {
                            if (material_id == 345) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                        }
                    }
                } else {
                    if (material_id <= 357) {
                        if (material_id <= 353) {
                            if (material_id == 353) { builtin_material = BUILTIN_FINISH_048; }
                        } else {
                            if (material_id == 357) { builtin_material = BUILTIN_FINISH_048; }
                        }
                    } else {
                        if (material_id == 369) { builtin_material = BUILTIN_FINISH_048; }
                    }
                }
            } else {
                if (material_id <= 397) {
                    if (material_id <= 389) {
                        if (material_id <= 373) {
                            if (material_id == 373) { builtin_material = BUILTIN_FINISH_040; }
                        } else {
                            if (material_id == 389) { builtin_material = BUILTIN_FINISH_048; }
                        }
                    } else {
                        if (material_id <= 393) {
                            if (material_id == 393) { builtin_material = BUILTIN_FINISH_048; }
                        } else {
                            if (material_id == 397) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 160.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0); }
                        }
                    }
                } else {
                    if (material_id <= 417) {
                        if (material_id <= 413) {
                            if (material_id == 413) {
                                if (BuiltinMask06(albedo_srgb)) {
                                    builtin_material = BUILTIN_FINISH_044;
                                } else {
                                    builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.72, 0.58, 30.0, 225.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 90.0);
                                }
                            }
                        } else {
                            if (material_id == 417) {
                                if (BuiltinMask07(albedo_srgb)) {
                                    builtin_material = BUILTIN_FINISH_036;
                                } else {
                                    builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.55, 80.0, 240.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0);
                                }
                            }
                        }
                    } else {
                        if (material_id == 421) {
                            if (BuiltinMask07(albedo_srgb)) {
                                builtin_material = BUILTIN_FINISH_036;
                            } else if (BuiltinMask08(albedo_srgb)) {
                                builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                            } else {
                                builtin_material = BUILTIN_FINISH_019;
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
                                            if (BuiltinMask09(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 124.0, 180.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 517) {
                                            if (BuiltinMask10(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.89, 0.55, 206.0, 233.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else if (BuiltinMask11(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.94, 0.55, 117.0, 138.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.94, 0.88, 115.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 521) {
                                        if (material_id == 521) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 93.0, 151.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 525) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.74, 179.0, 255.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 533) {
                                    if (material_id <= 529) {
                                        if (material_id == 529) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.54, 0.46, 188.0, 240.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 533) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.66, 160.0, 242.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 537) {
                                        if (material_id == 537) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 113.0, 177.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 541) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 101.0, 192.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 557) {
                                if (material_id <= 549) {
                                    if (material_id <= 545) {
                                        if (material_id == 545) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.21, 0.11, 114.0, 194.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 549) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.35, 0.25, 57.0, 113.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 553) {
                                        if (material_id == 553) { builtin_material = BUILTIN_FINISH_026; }
                                    } else {
                                        if (material_id == 557) { builtin_material = BUILTIN_FINISH_015; }
                                    }
                                }
                            } else {
                                if (material_id <= 565) {
                                    if (material_id <= 561) {
                                        if (material_id == 561) { builtin_material = BUILTIN_FINISH_033; }
                                    } else {
                                        if (material_id == 565) { builtin_material = BUILTIN_FINISH_017; }
                                    }
                                } else {
                                    if (material_id <= 569) {
                                        if (material_id == 569) { builtin_material = BUILTIN_FINISH_009; }
                                    } else {
                                        if (material_id == 573) { builtin_material = BUILTIN_FINISH_032; }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 605) {
                            if (material_id <= 589) {
                                if (material_id <= 581) {
                                    if (material_id <= 577) {
                                        if (material_id == 577) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.7, 73.0, 152.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 581) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.81, 0.71, 76.0, 139.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 585) {
                                        if (material_id == 585) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 10.0, 43.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 589) { builtin_material = BUILTIN_FINISH_006; }
                                    }
                                }
                            } else {
                                if (material_id <= 597) {
                                    if (material_id <= 593) {
                                        if (material_id == 593) { builtin_material = BUILTIN_FINISH_037; }
                                    } else {
                                        if (material_id == 597) { builtin_material = BUILTIN_FINISH_003; }
                                    }
                                } else {
                                    if (material_id <= 601) {
                                        if (material_id == 601) { builtin_material = BUILTIN_FINISH_002; }
                                    } else {
                                        if (material_id == 605) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 621) {
                                if (material_id <= 613) {
                                    if (material_id <= 609) {
                                        if (material_id == 609) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.8, 52.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 613) {
                                            if (BuiltinMask12(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_027;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 617) {
                                        if (material_id == 617) {
                                            if (BuiltinMask13(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_023;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_032;
                                            }
                                        }
                                    } else {
                                        if (material_id == 621) {
                                            if (BuiltinMask14(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_022;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_032;
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 629) {
                                    if (material_id <= 625) {
                                        if (material_id == 625) {
                                            if (BuiltinMask15(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_037;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    } else {
                                        if (material_id == 629) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.87, 0.81, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 633) {
                                        if (material_id == 633) {
                                            if (BuiltinMask16(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_020;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    } else {
                                        if (material_id == 637) { builtin_material = BUILTIN_FINISH_023; }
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
                                        if (material_id == 641) { builtin_material = BUILTIN_FINISH_029; }
                                    } else {
                                        if (material_id == 645) { builtin_material = BUILTIN_FINISH_042; }
                                    }
                                } else {
                                    if (material_id <= 649) {
                                        if (material_id == 649) { builtin_material = BUILTIN_FINISH_046; }
                                    } else {
                                        if (material_id == 653) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.87, 0.81, 43.0, 101.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 661) {
                                    if (material_id <= 657) {
                                        if (material_id == 657) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.78, 43.0, 86.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 661) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.75, 0.65, 95.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 665) {
                                        if (material_id == 665) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.77, 0.67, 90.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 669) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.75, 0.65, 100.0, 218.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 685) {
                                if (material_id <= 677) {
                                    if (material_id <= 673) {
                                        if (material_id == 673) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_039;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 104.0, 143.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 677) { builtin_material = BUILTIN_FINISH_014; }
                                    }
                                } else {
                                    if (material_id <= 681) {
                                        if (material_id == 681) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 97.0, 181.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 685) {
                                            if (BuiltinMask18(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_041;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_040;
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 693) {
                                    if (material_id <= 689) {
                                        if (material_id == 689) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.66, 0.56, 89.0, 154.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 693) {
                                            if (BuiltinMask18(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_038;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_025;
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 697) {
                                        if (material_id == 697) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 116.0, 168.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 701) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 139.0, 233.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 733) {
                            if (material_id <= 717) {
                                if (material_id <= 709) {
                                    if (material_id <= 705) {
                                        if (material_id == 705) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 70.0, 144.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 709) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_028;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.71, 0.63, 48.0, 121.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 713) {
                                        if (material_id == 713) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.77, 0.69, 53.0, 122.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 717) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.54, 0.46, 36.0, 110.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 725) {
                                    if (material_id <= 721) {
                                        if (material_id == 721) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.64, 36.0, 110.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 725) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.85, 0.75, 36.0, 76.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 729) {
                                        if (material_id == 729) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.81, 0.73, 17.0, 59.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 733) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.45, 0.35, 17.0, 76.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 749) {
                                if (material_id <= 741) {
                                    if (material_id <= 737) {
                                        if (material_id == 737) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.66, 37.0, 116.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 741) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 52.0, 92.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 745) {
                                        if (material_id == 745) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.36, 0.28, 52.0, 137.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 749) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_034;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.68, 31.0, 80.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 757) {
                                    if (material_id <= 753) {
                                        if (material_id == 753) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 79.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 757) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.67, 0.57, 72.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 761) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.65, 0.55, 65.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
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
                                        if (BuiltinMask19(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_016;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_038;
                                        }
                                    }
                                } else {
                                    if (material_id == 773) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.66, 29.0, 137.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 777) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 74.0, 230.0), 1.0, 0.0, 0.0); }
                            }
                        } else {
                            if (material_id <= 785) {
                                if (material_id <= 781) {
                                    if (material_id == 781) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.32, 0.22, 148.0, 246.0), 1.0, 0.0, 0.0); }
                                } else {
                                    if (material_id == 785) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.41, 0.31, 31.0, 88.0), 1.0, 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 789) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.69, 0.59, 87.0, 224.0), 1.0, 0.0, 0.0); }
                            }
                        }
                    } else {
                        if (material_id <= 801) {
                            if (material_id <= 797) {
                                if (material_id <= 793) {
                                    if (material_id == 793) { builtin_material = BUILTIN_FINISH_043; }
                                } else {
                                    if (material_id == 797) { builtin_material = BUILTIN_FINISH_017; }
                                }
                            } else {
                                if (material_id == 801) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 150.0, 245.0), BUILTIN_DIELECTRIC_SELECTOR(44.0), 0.0, 0.0); }
                            }
                        } else {
                            if (material_id <= 809) {
                                if (material_id <= 805) {
                                    if (material_id == 805) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 118.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(13.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 809) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.29, 0.19, 115.0, 230.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 813) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 71.0, 163.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.0, 0.0); }
                            }
                        }
                    }
                } else {
                    if (material_id <= 841) {
                        if (material_id <= 829) {
                            if (material_id <= 825) {
                                if (material_id <= 821) {
                                    if (material_id == 821) { builtin_material = BUILTIN_FINISH_001; }
                                } else {
                                    if (material_id == 825) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.3, 0.08, 0.0, 47.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 829) {
                                    if (BuiltinMask20(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_007;
                                    } else {
                                        builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.3, 0.08, 0.0, 47.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 837) {
                                if (material_id <= 833) {
                                    if (material_id == 833) { builtin_material = BUILTIN_FINISH_029; }
                                } else {
                                    if (material_id == 837) {
                                        if (BuiltinMask21(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_031;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_029;
                                        }
                                    }
                                }
                            } else {
                                if (material_id == 841) {
                                    if (BuiltinMask22(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_030;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_029;
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 853) {
                            if (material_id <= 849) {
                                if (material_id <= 845) {
                                    if (material_id == 845) { builtin_material = BUILTIN_FINISH_029; }
                                } else {
                                    if (material_id == 849) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.26, 0.16, 86.0, 149.0), 1.0, 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 853) {
                                    if (BuiltinMask23(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_020;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_013;
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 861) {
                                if (material_id <= 857) {
                                    if (material_id == 857) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.64, 0.56, 104.0, 168.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 861) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.72, 92.0, 176.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 865) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.6, 0.48, 56.0, 90.0), 1.0, 0.0, 0.0); }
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
                                        if (material_id == 1025) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 44.4, 151.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1029) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.78, 44.4, 123.4), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1033) {
                                        if (material_id == 1033) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.62, 26.1, 101.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1037) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.82, 26.1, 61.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1045) {
                                    if (material_id <= 1041) {
                                        if (material_id == 1041) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.58, 51.7, 255.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1045) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.64, 51.7, 255.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1049) {
                                        if (material_id == 1049) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.62, 48.9, 142.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1053) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 48.9, 100.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1069) {
                                if (material_id <= 1061) {
                                    if (material_id <= 1057) {
                                        if (material_id == 1057) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 71.2, 133.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1061) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 75.3, 133.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1065) {
                                        if (material_id == 1065) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 32.8, 70.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1069) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 32.8, 70.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1077) {
                                    if (material_id <= 1073) {
                                        if (material_id == 1073) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 52.3, 241.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1077) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 52.3, 116.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1081) {
                                        if (material_id == 1081) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.78, 0.62, 26.3, 204.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1085) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.74, 26.3, 60.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1117) {
                            if (material_id <= 1101) {
                                if (material_id <= 1093) {
                                    if (material_id <= 1089) {
                                        if (material_id == 1089) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 42.0, 84.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1093) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 48.9, 84.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1097) {
                                        if (material_id == 1097) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 26.1, 84.5), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1101) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.78, 26.1, 68.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1109) {
                                    if (material_id <= 1105) {
                                        if (material_id == 1105) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 41.6, 134.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1109) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 41.6, 118.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1113) {
                                        if (material_id == 1113) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 104.4, 163.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1117) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 77.6, 102.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1133) {
                                if (material_id <= 1125) {
                                    if (material_id <= 1121) {
                                        if (material_id == 1121) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 143.3, 194.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1125) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 112.8, 151.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1129) {
                                        if (material_id == 1129) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 92.8, 117.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1133) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 39.3, 65.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1141) {
                                    if (material_id <= 1137) {
                                        if (material_id == 1137) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 200.6, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1141) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 140.9, 198.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 1145) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 42.0, 76.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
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
                                        if (material_id == 1149) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 58.7, 90.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1153) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 83.6, 145.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1157) {
                                        if (material_id == 1157) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 82.3, 160.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1161) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 61.8, 105.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1169) {
                                    if (material_id <= 1165) {
                                        if (material_id == 1165) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 140.0, 201.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1169) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 75.6, 149.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1173) {
                                        if (material_id == 1173) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 82.6, 123.7), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1177) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 28.2, 59.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1193) {
                                if (material_id <= 1185) {
                                    if (material_id <= 1181) {
                                        if (material_id == 1181) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 181.0, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1185) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 147.9, 207.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1189) {
                                        if (material_id == 1189) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 42.0, 88.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1193) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 38.1, 79.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1201) {
                                    if (material_id <= 1197) {
                                        if (material_id == 1197) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 47.5, 124.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1201) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 61.0, 151.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 1205) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 54.5, 118.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1237) {
                            if (material_id <= 1221) {
                                if (material_id <= 1213) {
                                    if (material_id <= 1209) {
                                        if (material_id == 1209) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 140.0, 246.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1213) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 75.6, 170.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1217) {
                                        if (material_id == 1217) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 67.4, 134.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1221) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 28.2, 79.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1229) {
                                    if (material_id <= 1225) {
                                        if (material_id == 1225) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 74.0, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1229) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 147.9, 216.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1233) {
                                        if (material_id == 1233) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 42.0, 96.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1237) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 47.8, 98.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1253) {
                                if (material_id <= 1245) {
                                    if (material_id <= 1241) {
                                        if (material_id == 1241) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 74.7, 148.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1245) { builtin_material = BUILTIN_FINISH_018; }
                                    }
                                } else {
                                    if (material_id <= 1249) {
                                        if (material_id == 1249) { builtin_material = BUILTIN_FINISH_008; }
                                    } else {
                                        if (material_id == 1253) { builtin_material = BUILTIN_FINISH_053; }
                                    }
                                }
                            } else {
                                if (material_id <= 1261) {
                                    if (material_id <= 1257) {
                                        if (material_id == 1257) { builtin_material = BUILTIN_FINISH_035; }
                                    } else {
                                        if (material_id == 1261) { builtin_material = BUILTIN_FINISH_024; }
                                    }
                                } else {
                                    if (material_id == 1265) { builtin_material = BUILTIN_FINISH_011; }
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
                                    if (BuiltinMask24(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_049;
                                    } else if (BuiltinMask25(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_050;
                                    } else if (BuiltinMask26(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_051;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1285) { builtin_material = BUILTIN_FINISH_010; }
                            }
                        } else {
                            if (material_id <= 1289) {
                                if (material_id == 1289) {
                                    if (BuiltinMask27(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1293) {
                                    if (BuiltinMask28(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1301) {
                            if (material_id <= 1297) {
                                if (material_id == 1297) {
                                    if (BuiltinMask29(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_021;
                                    } else if (BuiltinMask30(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_004;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_017;
                                    }
                                }
                            } else {
                                if (material_id == 1301) { builtin_material = BUILTIN_FINISH_012; }
                            }
                        } else {
                            if (material_id <= 1305) {
                                if (material_id == 1305) {
                                    if (BuiltinMask31(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1309) {
                                    if (BuiltinMask32(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_005;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1325) {
                        if (material_id <= 1317) {
                            if (material_id <= 1313) {
                                if (material_id == 1313) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1317) { builtin_material = BUILTIN_FINISH_052; }
                            }
                        } else {
                            if (material_id <= 1321) {
                                if (material_id == 1321) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1325) { builtin_material = BUILTIN_FINISH_052; }
                            }
                        }
                    } else {
                        if (material_id <= 1333) {
                            if (material_id <= 1329) {
                                if (material_id == 1329) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1333) {
                                    if (BuiltinMask15(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        } else {
                            if (material_id == 1337) {
                                if (BuiltinMask33(albedo_srgb)) {
                                    builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.2, 0.6, 100.0, 255.0), 0.0);
                                } else if (BuiltinMask34(albedo_srgb)) {
                                    builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.15, 0.9, 80.0, 255.0), 0.0);
                                } else {
                                    builtin_material = BUILTIN_FINISH_047;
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
                                    if (material_id == 257) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 230.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                                } else {
                                    if (material_id == 261) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 220.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                                }
                            } else {
                                if (material_id == 265) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 160.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 160.0); }
                            }
                        } else {
                            if (material_id <= 273) {
                                if (material_id <= 269) {
                                    if (material_id == 269) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                                } else {
                                    if (material_id == 273) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                                }
                            } else {
                                if (material_id == 277) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 180.0); }
                            }
                        }
                    } else {
                        if (material_id <= 289) {
                            if (material_id <= 285) {
                                if (material_id <= 281) {
                                    if (material_id == 281) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.7, 120.0, 210.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 285) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 20.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 289) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 90.0, 250.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 190.0); }
                            }
                        } else {
                            if (material_id <= 293) {
                                if (material_id == 293) { builtin_material = BUILTIN_FINISH_048; }
                            } else {
                                if (material_id == 297) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        }
                    }
                } else {
                    if (material_id <= 317) {
                        if (material_id <= 309) {
                            if (material_id <= 305) {
                                if (material_id <= 301) {
                                    if (material_id == 301) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 305) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 309) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        } else {
                            if (material_id <= 313) {
                                if (material_id == 313) { builtin_material = BUILTIN_FINISH_048; }
                            } else {
                                if (material_id == 317) {
                                    if (BuiltinMask01(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.64, 60.0, 130.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.25, 130.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.64, 60.0, 130.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 130.0);
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 329) {
                            if (material_id <= 325) {
                                if (material_id <= 321) {
                                    if (material_id == 321) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                } else {
                                    if (material_id == 325) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 329) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 80.0, 215.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                            }
                        } else {
                            if (material_id <= 333) {
                                if (material_id == 333) {
                                    if (BuiltinMask02(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    }
                                }
                            } else {
                                if (material_id == 337) { builtin_material = vec4(BuiltinRampRB(albedo_srgb, 0.82, 0.94, -20.0, 220.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 190.0); }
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
                                    if (material_id == 341) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                } else {
                                    if (material_id == 345) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.58, 50.0, 260.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 150.0); }
                                }
                            } else {
                                if (material_id == 349) {
                                    if (BuiltinMask03(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 60.0, 200.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_041;
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 357) {
                                if (material_id <= 353) {
                                    if (material_id == 353) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 357) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 361) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 60.0, 200.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0); }
                            }
                        }
                    } else {
                        if (material_id <= 373) {
                            if (material_id <= 369) {
                                if (material_id <= 365) {
                                    if (material_id == 365) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.78, 0.6, 70.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 140.0); }
                                } else {
                                    if (material_id == 369) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 373) { builtin_material = BUILTIN_FINISH_040; }
                            }
                        } else {
                            if (material_id <= 377) {
                                if (material_id == 377) {
                                    if (BuiltinMask04(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 120.0, 250.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.6, 160.0);
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.62, 60.0, 150.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 160.0);
                                    }
                                }
                            } else {
                                if (material_id == 381) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 20.0, 145.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 160.0); }
                            }
                        }
                    }
                } else {
                    if (material_id <= 401) {
                        if (material_id <= 393) {
                            if (material_id <= 389) {
                                if (material_id <= 385) {
                                    if (material_id == 385) { builtin_material = BUILTIN_FINISH_048; }
                                } else {
                                    if (material_id == 389) { builtin_material = BUILTIN_FINISH_048; }
                                }
                            } else {
                                if (material_id == 393) { builtin_material = BUILTIN_FINISH_048; }
                            }
                        } else {
                            if (material_id <= 397) {
                                if (material_id == 397) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 160.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0); }
                            } else {
                                if (material_id == 401) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 75.0, 135.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0); }
                            }
                        }
                    } else {
                        if (material_id <= 413) {
                            if (material_id <= 409) {
                                if (material_id <= 405) {
                                    if (material_id == 405) {
                                        if (BuiltinMask05(albedo_srgb)) {
                                            builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 175.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.55, 70.0);
                                        } else {
                                            builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.88, 0.72, 70.0, 175.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 70.0);
                                        }
                                    }
                                } else {
                                    if (material_id == 409) { builtin_material = BUILTIN_FINISH_032; }
                                }
                            } else {
                                if (material_id == 413) {
                                    if (BuiltinMask06(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_044;
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.72, 0.58, 30.0, 225.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 90.0);
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 417) {
                                if (material_id == 417) {
                                    if (BuiltinMask07(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_036;
                                    } else {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.8, 0.55, 80.0, 240.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 0.0);
                                    }
                                }
                            } else {
                                if (material_id == 421) {
                                    if (BuiltinMask07(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_036;
                                    } else if (BuiltinMask08(albedo_srgb)) {
                                        builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.82, 0.55, 85.0, 185.0), BUILTIN_DIELECTRIC_SELECTOR(9.0), 0.0, 170.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_019;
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
                                            if (BuiltinMask09(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.55, 124.0, 180.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 517) {
                                            if (BuiltinMask10(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.89, 0.55, 206.0, 233.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else if (BuiltinMask11(albedo_srgb)) {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.94, 0.55, 117.0, 138.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.94, 0.88, 115.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 521) {
                                        if (material_id == 521) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 93.0, 151.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 525) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.74, 179.0, 255.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 533) {
                                    if (material_id <= 529) {
                                        if (material_id == 529) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.54, 0.46, 188.0, 240.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 533) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.66, 160.0, 242.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 537) {
                                        if (material_id == 537) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 113.0, 177.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 541) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 101.0, 192.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 557) {
                                if (material_id <= 549) {
                                    if (material_id <= 545) {
                                        if (material_id == 545) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.21, 0.11, 114.0, 194.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 549) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.35, 0.25, 57.0, 113.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 553) {
                                        if (material_id == 553) { builtin_material = BUILTIN_FINISH_026; }
                                    } else {
                                        if (material_id == 557) { builtin_material = BUILTIN_FINISH_015; }
                                    }
                                }
                            } else {
                                if (material_id <= 565) {
                                    if (material_id <= 561) {
                                        if (material_id == 561) { builtin_material = BUILTIN_FINISH_033; }
                                    } else {
                                        if (material_id == 565) { builtin_material = BUILTIN_FINISH_017; }
                                    }
                                } else {
                                    if (material_id <= 569) {
                                        if (material_id == 569) { builtin_material = BUILTIN_FINISH_009; }
                                    } else {
                                        if (material_id == 573) { builtin_material = BUILTIN_FINISH_032; }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 605) {
                            if (material_id <= 589) {
                                if (material_id <= 581) {
                                    if (material_id <= 577) {
                                        if (material_id == 577) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.7, 73.0, 152.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 581) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.81, 0.71, 76.0, 139.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 585) {
                                        if (material_id == 585) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 10.0, 43.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 589) { builtin_material = BUILTIN_FINISH_006; }
                                    }
                                }
                            } else {
                                if (material_id <= 597) {
                                    if (material_id <= 593) {
                                        if (material_id == 593) { builtin_material = BUILTIN_FINISH_037; }
                                    } else {
                                        if (material_id == 597) { builtin_material = BUILTIN_FINISH_003; }
                                    }
                                } else {
                                    if (material_id <= 601) {
                                        if (material_id == 601) { builtin_material = BUILTIN_FINISH_002; }
                                    } else {
                                        if (material_id == 605) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.91, 0.85, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 621) {
                                if (material_id <= 613) {
                                    if (material_id <= 609) {
                                        if (material_id == 609) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.8, 52.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 613) {
                                            if (BuiltinMask12(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_027;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 617) {
                                        if (material_id == 617) {
                                            if (BuiltinMask13(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_023;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_032;
                                            }
                                        }
                                    } else {
                                        if (material_id == 621) {
                                            if (BuiltinMask14(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_022;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_032;
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 629) {
                                    if (material_id <= 625) {
                                        if (material_id == 625) {
                                            if (BuiltinMask15(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_037;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    } else {
                                        if (material_id == 629) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.87, 0.81, 66.0, 141.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 633) {
                                        if (material_id == 633) {
                                            if (BuiltinMask16(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_020;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_045;
                                            }
                                        }
                                    } else {
                                        if (material_id == 637) { builtin_material = BUILTIN_FINISH_023; }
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
                                        if (material_id == 641) { builtin_material = BUILTIN_FINISH_029; }
                                    } else {
                                        if (material_id == 645) { builtin_material = BUILTIN_FINISH_042; }
                                    }
                                } else {
                                    if (material_id <= 649) {
                                        if (material_id == 649) { builtin_material = BUILTIN_FINISH_046; }
                                    } else {
                                        if (material_id == 653) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.87, 0.81, 43.0, 101.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 661) {
                                    if (material_id <= 657) {
                                        if (material_id == 657) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.78, 43.0, 86.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 661) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.75, 0.65, 95.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 665) {
                                        if (material_id == 665) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.77, 0.67, 90.0, 226.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 669) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.75, 0.65, 100.0, 218.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 685) {
                                if (material_id <= 677) {
                                    if (material_id <= 673) {
                                        if (material_id == 673) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_039;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 104.0, 143.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    } else {
                                        if (material_id == 677) { builtin_material = BUILTIN_FINISH_014; }
                                    }
                                } else {
                                    if (material_id <= 681) {
                                        if (material_id == 681) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 97.0, 181.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 685) {
                                            if (BuiltinMask18(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_041;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_040;
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 693) {
                                    if (material_id <= 689) {
                                        if (material_id == 689) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.66, 0.56, 89.0, 154.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 693) {
                                            if (BuiltinMask18(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_038;
                                            } else {
                                                builtin_material = BUILTIN_FINISH_025;
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 697) {
                                        if (material_id == 697) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 116.0, 168.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 701) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 139.0, 233.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 733) {
                            if (material_id <= 717) {
                                if (material_id <= 709) {
                                    if (material_id <= 705) {
                                        if (material_id == 705) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.7, 70.0, 144.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 709) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_028;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.71, 0.63, 48.0, 121.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                } else {
                                    if (material_id <= 713) {
                                        if (material_id == 713) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.77, 0.69, 53.0, 122.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 717) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.54, 0.46, 36.0, 110.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 725) {
                                    if (material_id <= 721) {
                                        if (material_id == 721) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.64, 36.0, 110.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 725) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.85, 0.75, 36.0, 76.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 729) {
                                        if (material_id == 729) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.81, 0.73, 17.0, 59.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 733) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.45, 0.35, 17.0, 76.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 749) {
                                if (material_id <= 741) {
                                    if (material_id <= 737) {
                                        if (material_id == 737) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.66, 37.0, 116.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 741) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 52.0, 92.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 745) {
                                        if (material_id == 745) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.36, 0.28, 52.0, 137.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 749) {
                                            if (BuiltinMask17(albedo_srgb)) {
                                                builtin_material = BUILTIN_FINISH_034;
                                            } else {
                                                builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.68, 31.0, 80.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                            }
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 757) {
                                    if (material_id <= 753) {
                                        if (material_id == 753) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.83, 0.75, 79.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 757) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.67, 0.57, 72.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 761) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.65, 0.55, 65.0, 131.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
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
                                        if (BuiltinMask19(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_016;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_038;
                                        }
                                    }
                                } else {
                                    if (material_id == 773) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.66, 29.0, 137.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id <= 777) {
                                    if (material_id == 777) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.43, 0.33, 74.0, 230.0), 1.0, 0.0, 0.0); }
                                } else {
                                    if (material_id == 781) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.32, 0.22, 148.0, 246.0), 1.0, 0.0, 0.0); }
                                }
                            }
                        } else {
                            if (material_id <= 789) {
                                if (material_id <= 785) {
                                    if (material_id == 785) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.41, 0.31, 31.0, 88.0), 1.0, 0.0, 0.0); }
                                } else {
                                    if (material_id == 789) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.69, 0.59, 87.0, 224.0), 1.0, 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 793) { builtin_material = BUILTIN_FINISH_043; }
                            }
                        }
                    } else {
                        if (material_id <= 809) {
                            if (material_id <= 801) {
                                if (material_id <= 797) {
                                    if (material_id == 797) { builtin_material = BUILTIN_FINISH_017; }
                                } else {
                                    if (material_id == 801) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 150.0, 245.0), BUILTIN_DIELECTRIC_SELECTOR(44.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id <= 805) {
                                    if (material_id == 805) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 118.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(13.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 809) { builtin_material = vec4(BuiltinRampValue(albedo_srgb, 0.29, 0.19, 115.0, 230.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            }
                        } else {
                            if (material_id <= 817) {
                                if (material_id <= 813) {
                                    if (material_id == 813) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 71.0, 163.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 817) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.1, 0.0); }
                                }
                            } else {
                                if (material_id == 821) { builtin_material = BUILTIN_FINISH_001; }
                            }
                        }
                    }
                } else {
                    if (material_id <= 849) {
                        if (material_id <= 837) {
                            if (material_id <= 829) {
                                if (material_id <= 825) {
                                    if (material_id == 825) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.3, 0.08, 0.0, 47.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                } else {
                                    if (material_id == 829) {
                                        if (BuiltinMask20(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_007;
                                        } else {
                                            builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.3, 0.08, 0.0, 47.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0);
                                        }
                                    }
                                }
                            } else {
                                if (material_id <= 833) {
                                    if (material_id == 833) { builtin_material = BUILTIN_FINISH_029; }
                                } else {
                                    if (material_id == 837) {
                                        if (BuiltinMask21(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_031;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_029;
                                        }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 845) {
                                if (material_id <= 841) {
                                    if (material_id == 841) {
                                        if (BuiltinMask22(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_030;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_029;
                                        }
                                    }
                                } else {
                                    if (material_id == 845) { builtin_material = BUILTIN_FINISH_029; }
                                }
                            } else {
                                if (material_id == 849) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.26, 0.16, 86.0, 149.0), 1.0, 0.0, 0.0); }
                            }
                        }
                    } else {
                        if (material_id <= 861) {
                            if (material_id <= 857) {
                                if (material_id <= 853) {
                                    if (material_id == 853) {
                                        if (BuiltinMask23(albedo_srgb)) {
                                            builtin_material = BUILTIN_FINISH_020;
                                        } else {
                                            builtin_material = BUILTIN_FINISH_013;
                                        }
                                    }
                                } else {
                                    if (material_id == 857) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.64, 0.56, 104.0, 168.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                                }
                            } else {
                                if (material_id == 861) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.72, 92.0, 176.0), BUILTIN_DIELECTRIC_SELECTOR(10.0), 0.0, 0.0); }
                            }
                        } else {
                            if (material_id <= 869) {
                                if (material_id <= 865) {
                                    if (material_id == 865) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.6, 0.48, 56.0, 90.0), 1.0, 0.0, 0.0); }
                                } else {
                                    if (material_id == 869) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 251.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.27, 0.0); }
                                }
                            } else {
                                if (material_id == 873) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.11, 0.05, 83.0, 216.0), BUILTIN_DIELECTRIC_SELECTOR(12.0), 0.33, 0.0); }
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
                                        if (material_id == 1025) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 44.4, 151.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1029) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.78, 44.4, 123.4), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1033) {
                                        if (material_id == 1033) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.62, 26.1, 101.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1037) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.9, 0.82, 26.1, 61.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1045) {
                                    if (material_id <= 1041) {
                                        if (material_id == 1041) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.74, 0.58, 51.7, 255.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1045) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.76, 0.64, 51.7, 255.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1049) {
                                        if (material_id == 1049) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.62, 48.9, 142.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1053) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 48.9, 100.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1069) {
                                if (material_id <= 1061) {
                                    if (material_id <= 1057) {
                                        if (material_id == 1057) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 71.2, 133.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1061) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 75.3, 133.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1065) {
                                        if (material_id == 1065) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 32.8, 70.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1069) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 32.8, 70.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1077) {
                                    if (material_id <= 1073) {
                                        if (material_id == 1073) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 52.3, 241.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1077) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 52.3, 116.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1081) {
                                        if (material_id == 1081) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.78, 0.62, 26.3, 204.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1085) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.74, 26.3, 60.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1117) {
                            if (material_id <= 1101) {
                                if (material_id <= 1093) {
                                    if (material_id <= 1089) {
                                        if (material_id == 1089) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 42.0, 84.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1093) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.88, 0.8, 48.9, 84.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1097) {
                                        if (material_id == 1097) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.82, 0.62, 26.1, 84.5), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1101) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.86, 0.78, 26.1, 68.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1109) {
                                    if (material_id <= 1105) {
                                        if (material_id == 1105) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.8, 0.62, 41.6, 134.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1109) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.84, 0.76, 41.6, 118.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1113) {
                                        if (material_id == 1113) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 104.4, 163.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1117) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 77.6, 102.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1133) {
                                if (material_id <= 1125) {
                                    if (material_id <= 1121) {
                                        if (material_id == 1121) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 143.3, 194.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1125) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 112.8, 151.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1129) {
                                        if (material_id == 1129) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 92.8, 117.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1133) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 39.3, 65.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1141) {
                                    if (material_id <= 1137) {
                                        if (material_id == 1137) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 200.6, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1141) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 140.9, 198.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 1145) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 42.0, 76.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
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
                                        if (material_id == 1149) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 58.7, 90.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1153) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.44, 0.36, 83.6, 145.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1157) {
                                        if (material_id == 1157) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 82.3, 160.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1161) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 61.8, 105.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1169) {
                                    if (material_id <= 1165) {
                                        if (material_id == 1165) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 140.0, 201.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1169) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 75.6, 149.9), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1173) {
                                        if (material_id == 1173) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 82.6, 123.7), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1177) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 28.2, 59.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1193) {
                                if (material_id <= 1185) {
                                    if (material_id <= 1181) {
                                        if (material_id == 1181) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 181.0, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1185) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 147.9, 207.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1189) {
                                        if (material_id == 1189) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 42.0, 88.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1193) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 38.1, 79.3), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1201) {
                                    if (material_id <= 1197) {
                                        if (material_id == 1197) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.57, 0.47, 47.5, 124.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1201) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 61.0, 151.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id == 1205) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 54.5, 118.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1237) {
                            if (material_id <= 1221) {
                                if (material_id <= 1213) {
                                    if (material_id <= 1209) {
                                        if (material_id == 1209) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 140.0, 246.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1213) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 75.6, 170.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1217) {
                                        if (material_id == 1217) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 67.4, 134.0), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1221) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 28.2, 79.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            } else {
                                if (material_id <= 1229) {
                                    if (material_id <= 1225) {
                                        if (material_id == 1225) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 74.0, 251.6), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1229) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 147.9, 216.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                } else {
                                    if (material_id <= 1233) {
                                        if (material_id == 1233) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 42.0, 96.2), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1237) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 47.8, 98.8), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1253) {
                                if (material_id <= 1245) {
                                    if (material_id <= 1241) {
                                        if (material_id == 1241) { builtin_material = vec4(BuiltinRampLuma(albedo_srgb, 0.72, 0.62, 74.7, 148.1), BUILTIN_DIELECTRIC_SELECTOR(11.0), 0.0, 0.0); }
                                    } else {
                                        if (material_id == 1245) { builtin_material = BUILTIN_FINISH_018; }
                                    }
                                } else {
                                    if (material_id <= 1249) {
                                        if (material_id == 1249) { builtin_material = BUILTIN_FINISH_008; }
                                    } else {
                                        if (material_id == 1253) { builtin_material = BUILTIN_FINISH_053; }
                                    }
                                }
                            } else {
                                if (material_id <= 1261) {
                                    if (material_id <= 1257) {
                                        if (material_id == 1257) { builtin_material = BUILTIN_FINISH_035; }
                                    } else {
                                        if (material_id == 1261) { builtin_material = BUILTIN_FINISH_024; }
                                    }
                                } else {
                                    if (material_id == 1265) { builtin_material = BUILTIN_FINISH_011; }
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
                                    if (BuiltinMask24(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_049;
                                    } else if (BuiltinMask25(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_050;
                                    } else if (BuiltinMask26(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_051;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1285) { builtin_material = BUILTIN_FINISH_010; }
                            }
                        } else {
                            if (material_id <= 1289) {
                                if (material_id == 1289) {
                                    if (BuiltinMask27(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1293) {
                                    if (BuiltinMask28(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        }
                    } else {
                        if (material_id <= 1301) {
                            if (material_id <= 1297) {
                                if (material_id == 1297) {
                                    if (BuiltinMask29(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_021;
                                    } else if (BuiltinMask30(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_004;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_017;
                                    }
                                }
                            } else {
                                if (material_id == 1301) { builtin_material = BUILTIN_FINISH_012; }
                            }
                        } else {
                            if (material_id <= 1305) {
                                if (material_id == 1305) {
                                    if (BuiltinMask31(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1309) {
                                    if (BuiltinMask32(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_005;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        }
                    }
                } else {
                    if (material_id <= 1325) {
                        if (material_id <= 1317) {
                            if (material_id <= 1313) {
                                if (material_id == 1313) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1317) { builtin_material = BUILTIN_FINISH_052; }
                            }
                        } else {
                            if (material_id <= 1321) {
                                if (material_id == 1321) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1325) { builtin_material = BUILTIN_FINISH_052; }
                            }
                        }
                    } else {
                        if (material_id <= 1333) {
                            if (material_id <= 1329) {
                                if (material_id == 1329) { builtin_material = BUILTIN_FINISH_052; }
                            } else {
                                if (material_id == 1333) {
                                    if (BuiltinMask15(albedo_srgb)) {
                                        builtin_material = BUILTIN_FINISH_052;
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            }
                        } else {
                            if (material_id <= 1337) {
                                if (material_id == 1337) {
                                    if (BuiltinMask33(albedo_srgb)) {
                                        builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.2, 0.6, 100.0, 255.0), 0.0);
                                    } else if (BuiltinMask34(albedo_srgb)) {
                                        builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.15, 0.9, 80.0, 255.0), 0.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
                                    }
                                }
                            } else {
                                if (material_id == 1341) {
                                    if (BuiltinMask33(albedo_srgb)) {
                                        builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.2, 0.6, 100.0, 255.0), 0.0);
                                    } else if (BuiltinMask34(albedo_srgb)) {
                                        builtin_material = vec4(0.9, BUILTIN_DIELECTRIC_SELECTOR(10.0), BuiltinRampLuma(albedo_srgb, 0.15, 0.9, 80.0, 255.0), 0.0);
                                    } else {
                                        builtin_material = BUILTIN_FINISH_047;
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

#endif // LIB_MATERIAL_BUILTIN_PBR_BUILTIN_PBR_PROFILES_GLSL
