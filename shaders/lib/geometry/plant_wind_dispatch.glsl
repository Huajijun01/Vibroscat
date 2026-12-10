#ifndef LIB_GEOMETRY_PLANT_WIND_DISPATCH_GLSL
#define LIB_GEOMETRY_PLANT_WIND_DISPATCH_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

const int PLANT_WIND_ID_FIRST = 257;
const int PLANT_WIND_ID_LAST = 361;

// Wind class and compliance for a plant profile ID; class 0 means no wind.
int PlantWindClass(int material_id, out float compliance) {
    compliance = 0.0;
    if (material_id < PLANT_WIND_ID_FIRST || material_id > PLANT_WIND_ID_LAST) return 0;
    if (material_id <= 309) {
        if (material_id <= 281) {
            if (material_id <= 269) {
                if (material_id <= 261) {
                    if (material_id <= 257) {
                        if (material_id == 257) {
                            compliance = 1.0;
                            return 4;
                        }
                    } else {
                        if (material_id == 261) {
                            compliance = 1.0;
                            return 4;
                        }
                    }
                } else {
                    if (material_id <= 265) {
                        if (material_id == 265) {
                            compliance = 1.0;
                            return 4;
                        }
                    } else {
                        if (material_id == 269) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                }
            } else {
                if (material_id <= 277) {
                    if (material_id <= 273) {
                        if (material_id == 273) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 277) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                } else {
                    if (material_id == 281) {
                        compliance = 1.0;
                        return 1;
                    }
                }
            }
        } else {
            if (material_id <= 297) {
                if (material_id <= 289) {
                    if (material_id <= 285) {
                        if (material_id == 285) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 289) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id <= 293) {
                        if (material_id == 293) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 297) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                }
            } else {
                if (material_id <= 305) {
                    if (material_id <= 301) {
                        if (material_id == 301) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 305) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 309) {
                        compliance = 1.0;
                        return 2;
                    }
                }
            }
        }
    } else {
        if (material_id <= 337) {
            if (material_id <= 325) {
                if (material_id <= 317) {
                    if (material_id <= 313) {
                        if (material_id == 313) {
                            compliance = 1.0;
                            return 3;
                        }
                    } else {
                        if (material_id == 317) {
                            compliance = 0.45;
                            return 1;
                        }
                    }
                } else {
                    if (material_id <= 321) {
                        if (material_id == 321) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 325) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                }
            } else {
                if (material_id <= 333) {
                    if (material_id <= 329) {
                        if (material_id == 329) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 333) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 337) {
                        compliance = 1.0;
                        return 1;
                    }
                }
            }
        } else {
            if (material_id <= 349) {
                if (material_id <= 345) {
                    if (material_id <= 341) {
                        if (material_id == 341) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 345) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                } else {
                    if (material_id == 349) {
                        compliance = 0.45;
                        return 1;
                    }
                }
            } else {
                if (material_id <= 357) {
                    if (material_id <= 353) {
                        if (material_id == 353) {
                            compliance = 0.45;
                            return 1;
                        }
                    } else {
                        if (material_id == 357) {
                            compliance = 0.45;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 361) {
                        compliance = 0.45;
                        return 1;
                    }
                }
            }
        }
    }
    return 0;
}

#endif // LIB_GEOMETRY_PLANT_WIND_DISPATCH_GLSL
