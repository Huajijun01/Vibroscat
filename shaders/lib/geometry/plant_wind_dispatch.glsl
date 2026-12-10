#ifndef LIB_GEOMETRY_PLANT_WIND_DISPATCH_GLSL
#define LIB_GEOMETRY_PLANT_WIND_DISPATCH_GLSL

// Generated from the built-in PBR material database; do not edit by hand.

const int PLANT_WIND_ID_FIRST = 257;
const int PLANT_WIND_ID_LAST = 340;

// Wind class and compliance for a plant profile ID; class 0 means no wind.
int PlantWindClass(int material_id, out float compliance) {
    compliance = 0.0;
    if (material_id < PLANT_WIND_ID_FIRST || material_id > PLANT_WIND_ID_LAST) return 0;
    if (material_id <= 296) {
        if (material_id <= 273) {
            if (material_id <= 267) {
                if (material_id <= 264) {
                    if (material_id <= 257) {
                        if (material_id == 257) {
                            compliance = 1.0;
                            return 4;
                        }
                    } else {
                        if (material_id == 264) {
                            compliance = 1.0;
                            return 4;
                        }
                    }
                } else {
                    if (material_id <= 266) {
                        if (material_id == 266) {
                            compliance = 1.0;
                            return 4;
                        }
                    } else {
                        if (material_id == 267) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                }
            } else {
                if (material_id <= 269) {
                    if (material_id <= 268) {
                        if (material_id == 268) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 269) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                } else {
                    if (material_id == 273) {
                        compliance = 1.0;
                        return 1;
                    }
                }
            }
        } else {
            if (material_id <= 292) {
                if (material_id <= 279) {
                    if (material_id <= 278) {
                        if (material_id == 278) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 279) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id <= 284) {
                        if (material_id == 284) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 292) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                }
            } else {
                if (material_id <= 295) {
                    if (material_id <= 293) {
                        if (material_id == 293) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 295) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 296) {
                        compliance = 1.0;
                        return 2;
                    }
                }
            }
        }
    } else {
        if (material_id <= 315) {
            if (material_id <= 310) {
                if (material_id <= 306) {
                    if (material_id <= 297) {
                        if (material_id == 297) {
                            compliance = 1.0;
                            return 3;
                        }
                    } else {
                        if (material_id == 306) {
                            compliance = 0.45;
                            return 1;
                        }
                    }
                } else {
                    if (material_id <= 309) {
                        if (material_id == 309) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 310) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                }
            } else {
                if (material_id <= 312) {
                    if (material_id <= 311) {
                        if (material_id == 311) {
                            compliance = 1.0;
                            return 1;
                        }
                    } else {
                        if (material_id == 312) {
                            compliance = 1.0;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 315) {
                        compliance = 1.0;
                        return 1;
                    }
                }
            }
        } else {
            if (material_id <= 330) {
                if (material_id <= 320) {
                    if (material_id <= 317) {
                        if (material_id == 317) {
                            compliance = 1.0;
                            return 2;
                        }
                    } else {
                        if (material_id == 320) {
                            compliance = 1.0;
                            return 3;
                        }
                    }
                } else {
                    if (material_id == 330) {
                        compliance = 0.45;
                        return 1;
                    }
                }
            } else {
                if (material_id <= 338) {
                    if (material_id <= 333) {
                        if (material_id == 333) {
                            compliance = 0.45;
                            return 1;
                        }
                    } else {
                        if (material_id == 338) {
                            compliance = 0.45;
                            return 1;
                        }
                    }
                } else {
                    if (material_id == 340) {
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
